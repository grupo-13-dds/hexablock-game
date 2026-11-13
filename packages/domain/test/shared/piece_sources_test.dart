import 'package:domain/shared/fixed_piece_source.dart';
import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/contracts/i_random_source.dart';
import 'package:domain/shared/weighted_piece_source.dart';
import 'package:test/test.dart';
import '../support/tag_cell.dart';

/// A scripted random source with a fixed seed: returns the given numbers in
/// order.
final class _FakeScriptedRandom implements IRandomSource {
  _FakeScriptedRandom(this._values);
  final List<int> _values;

  @override
  int get seed => 0;

  final List<int> asked = [];
  int _at = 0;

  @override
  int nextInt(int max) {
    asked.add(max);
    return _values[_at++];
  }

  /// A scripted source is shared, not copied: a copy would restart the
  /// script the test is reading.
  @override
  IRandomSource clone() => this;
}

/// A mutable piece, so a shared piece would be visible.
final class _FakeBox implements IClonable<_FakeBox> {
  _FakeBox(this.value);
  int value;

  @override
  _FakeBox clone() => _FakeBox(value);
}

void main() {
  group('WeightedPieceSource', () {
    test('should_ignore_later_changes_when_the_caller_mutates_the_map', () {
      // Arrange
      final input = {'a': 1};
      final source = WeightedPieceSource<String>(input);
      input['b'] = 100;
      final random = _FakeScriptedRandom([0]);

      // Act
      final pick = source.next(random);

      // Assert
      expect(pick, 'a');
      expect(random.asked, [1]);
    });

    test('should_pick_by_cumulative_weight_when_random_is_scripted', () {
      // Arrange
      final source = WeightedPieceSource<String>({'a': 3, 'b': 1});
      final random = _FakeScriptedRandom([0, 2, 3]);

      // Act
      final picks = [
        source.next(random),
        source.next(random),
        source.next(random),
      ];

      // Assert
      expect(picks, ['a', 'a', 'b']);
    });

    test('should_ask_for_a_number_below_the_total_weight_when_picking', () {
      // Arrange
      final source = WeightedPieceSource<String>({'a': 3, 'b': 2});
      final random = _FakeScriptedRandom([0]);

      // Act
      source.next(random);

      // Assert
      expect(random.asked, [5]);
    });

    test(
      'should_draw_below_the_weights_it_keeps_when_the_map_compares_keys_by_identity',
      () {
        // Arrange: two equal pieces that an identity map keeps apart; the
        // source's own copy compares by value, so it keeps one, with the last
        // weight.
        final first = Duration(seconds: 1);
        final second = Duration(seconds: 1);
        final weights = Map<Duration, int>.identity()
          ..[first] = 1
          ..[second] = 3;
        final source = WeightedPieceSource<Duration>(weights);
        final random = _FakeScriptedRandom([2]);

        // Act
        final pick = source.next(random);

        // Assert: the draw is out of 3, the weight the copy keeps, not 4.
        expect(random.asked, [3]);
        expect(pick, const Duration(seconds: 1));
      },
    );

    test('should_reject_an_empty_map_when_created', () {
      // Arrange / Act / Assert
      expect(() => WeightedPieceSource<String>({}), throwsArgumentError);
    });

    test('should_reject_non_positive_weights_when_created', () {
      // Arrange / Act / Assert
      expect(
        () => WeightedPieceSource<String>({'a': 1, 'b': 0}),
        throwsArgumentError,
      );
      expect(() => WeightedPieceSource<String>({'a': -1}), throwsArgumentError);
    });
  });

  group('FixedPieceSource', () {
    const a = FakeTagCell('a');
    const b = FakeTagCell('b');
    const c = FakeTagCell('c');

    test('should_ignore_later_changes_when_the_caller_mutates_the_list', () {
      // Arrange
      final input = [a, b];
      final source = FixedPieceSource<FakeTagCell>(input);
      input
        ..clear()
        ..add(c);
      final random = _FakeScriptedRandom([]);

      // Act
      final picks = [source.next(random), source.next(random)];

      // Assert
      expect(picks, [a, b]);
      expect(source.isExhausted, isTrue);
    });

    test('should_return_pieces_in_order_when_asked_repeatedly', () {
      // Arrange
      final source = FixedPieceSource<FakeTagCell>([a, b, c]);
      final random = _FakeScriptedRandom([]);

      // Act
      final picks = [
        source.next(random),
        source.next(random),
        source.next(random),
      ];

      // Assert
      expect(picks, [a, b, c]);
      expect(random.asked, isEmpty);
    });

    test('should_not_be_exhausted_when_a_piece_is_left', () {
      // Rule: FIT-04.
      // Arrange
      final source = FixedPieceSource<FakeTagCell>([a, b]);

      // Act
      source.next(_FakeScriptedRandom([]));

      // Assert
      expect(source.isExhausted, isFalse);
    });

    test('should_be_exhausted_when_every_piece_is_dealt', () {
      // Rule: FIT-04, FIT-07.
      // Arrange
      final source = FixedPieceSource<FakeTagCell>([a, b]);
      source.next(_FakeScriptedRandom([]));

      // Act
      source.next(_FakeScriptedRandom([]));

      // Assert
      expect(source.isExhausted, isTrue);
    });

    test(
      'should_throw_state_error_when_next_is_called_on_an_exhausted_source',
      () {
        // Rule: GEN-04.
        // Arrange
        final source = FixedPieceSource<FakeTagCell>([a]);
        source.next(_FakeScriptedRandom([]));

        // Act
        void nextAgain() => source.next(_FakeScriptedRandom([]));

        // Assert
        expect(nextAgain, throwsStateError);
      },
    );

    test('should_resume_from_the_same_piece_when_cloned_part_way', () {
      // Arrange: a state that holds the source clones it for undo.
      final source = FixedPieceSource<FakeTagCell>([a, b, c]);
      source.next(_FakeScriptedRandom([]));
      final saved = source.clone();

      // Act: the live source moves on; the saved copy must not.
      final live = source.next(_FakeScriptedRandom([]));
      final replayed = saved.next(_FakeScriptedRandom([]));

      // Assert
      expect(live, b);
      expect(replayed, b);
      expect(saved.isExhausted, source.isExhausted);
    });

    test('should_keep_its_pieces_when_the_caller_changes_them_later', () {
      // Arrange
      final box = _FakeBox(1);
      final source = FixedPieceSource<_FakeBox>([box]);

      // Act: the caller still holds the piece it handed over, and changes it.
      box.value = 99;
      final dealt = source.next(_FakeScriptedRandom([]));

      // Assert
      expect(dealt.value, 1);
    });

    test('should_deal_a_copy_when_a_piece_is_taken', () {
      // Arrange
      final piece = FakeTagCell('a');
      final source = FixedPieceSource<FakeTagCell>([piece]);

      // Act
      final dealt = source.next(_FakeScriptedRandom([]));

      // Assert
      expect(dealt, piece);
      expect(identical(dealt, piece), isFalse);
    });
  });

  group('IPieceSource held by a state', () {
    test('should_never_be_exhausted_when_the_source_is_weighted', () {
      // Arrange
      final source = WeightedPieceSource<FakeTagCell>({
        const FakeTagCell('a'): 1,
      });

      // Act
      for (var i = 0; i < 20; i++) {
        source.next(_FakeScriptedRandom([0]));
      }

      // Assert
      expect(source.isExhausted, isFalse);
    });

    test('should_draw_the_same_pieces_when_a_weighted_source_is_cloned', () {
      // Arrange
      final source = WeightedPieceSource<FakeTagCell>({
        const FakeTagCell('a'): 1,
        const FakeTagCell('b'): 3,
      });

      // Act
      final copy = source.clone();

      // Assert: both walk the same weights with the same numbers.
      expect(identical(copy, source), isFalse);
      expect(
        [
          for (final n in [0, 1, 3]) copy.next(_FakeScriptedRandom([n])),
        ],
        [
          for (final n in [0, 1, 3]) source.next(_FakeScriptedRandom([n])),
        ],
      );
    });

    test('should_keep_dealing_from_its_own_point_when_a_fixed_copy_draws', () {
      // Rule: FIT-09.
      // Arrange: the copy is what a snapshot of a state keeps.
      final source = FixedPieceSource<FakeTagCell>([
        const FakeTagCell('a'),
        const FakeTagCell('b'),
      ]);
      final copy = source.clone();

      // Act: the copy deals; the original has not moved.
      copy.next(_FakeScriptedRandom([]));

      // Assert
      expect(source.next(_FakeScriptedRandom([])), const FakeTagCell('a'));
    });
  });
}
