import 'package:domain/shared/fixed_piece_source.dart';
import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/contracts/i_random_source.dart';
import 'package:domain/shared/weighted_piece_source.dart';
import 'package:test/test.dart';
import '../support/tag_cell.dart';

/// A scripted random source: returns the given numbers in order.
final class _FakeScriptedRandom implements IRandomSource {
  _FakeScriptedRandom(this._values);
  final List<int> _values;
  final List<int> asked = [];
  int _at = 0;

  @override
  int nextInt(int max) {
    asked.add(max);
    return _values[_at++];
  }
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
    test('should_ignore_later_changes_when_the_caller_mutates_the_list', () {
      // Arrange
      final input = [('a', 1)];
      final source = WeightedPieceSource<String>(input);
      input.add(('b', 100));
      final random = _FakeScriptedRandom([0]);

      // Act
      final pick = source.next(random);

      // Assert
      expect(pick, 'a');
      expect(random.asked, [1]);
    });

    test('should_pick_by_cumulative_weight_when_random_is_scripted', () {
      // Arrange
      final source = WeightedPieceSource<String>([('a', 3), ('b', 1)]);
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
      final source = WeightedPieceSource<String>([('a', 3), ('b', 2)]);
      final random = _FakeScriptedRandom([0]);

      // Act
      source.next(random);

      // Assert
      expect(random.asked, [5]);
    });

    test('should_reject_an_empty_list_when_created', () {
      // Arrange / Act / Assert
      expect(() => WeightedPieceSource<String>([]), throwsArgumentError);
    });

    test('should_reject_non_positive_weights_when_created', () {
      // Arrange / Act / Assert
      expect(
        () => WeightedPieceSource<String>([('a', 1), ('b', 0)]),
        throwsArgumentError,
      );
      expect(
        () => WeightedPieceSource<String>([('a', -1)]),
        throwsArgumentError,
      );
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
      expect(source.remaining, 0);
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

    test('should_count_down_remaining_when_pieces_are_taken', () {
      // Arrange
      final source = FixedPieceSource<FakeTagCell>([a, b, c]);

      // Act
      source.next(_FakeScriptedRandom([]));

      // Assert
      expect(source.remaining, 2);
    });

    test('should_throw_state_error_when_exhausted', () {
      // Arrange
      final source = FixedPieceSource<FakeTagCell>([a]);
      source.next(_FakeScriptedRandom([]));

      // Act / Assert
      expect(() => source.next(_FakeScriptedRandom([])), throwsStateError);
    });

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
      expect(saved.remaining, source.remaining);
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

    test('should_deal_copies_in_order_when_taken_without_a_random_source', () {
      // Arrange
      final pieces = [FakeTagCell('a'), FakeTagCell('b')];
      final source = FixedPieceSource<FakeTagCell>(pieces);

      // Act
      final dealt = [source.take(), source.take()];

      // Assert
      expect(dealt, pieces);
      expect(identical(dealt.first, pieces.first), isFalse);
      expect(identical(dealt.last, pieces.last), isFalse);
      expect(source.remaining, 0);
    });

    test('should_throw_state_error_when_taken_after_it_is_exhausted', () {
      // Arrange
      final source = FixedPieceSource<FakeTagCell>([a]);
      source.take();

      // Act
      void takeAgain() => source.take();

      // Assert
      expect(takeAgain, throwsStateError);
    });
  });
}
