import 'package:domain/shared/fixed_piece_source.dart';
import 'package:domain/contracts/i_random_source.dart';
import 'package:domain/shared/weighted_piece_source.dart';
import 'package:test/test.dart';

/// A scripted random source: returns the given numbers in order.
final class _ScriptedRandom implements IRandomSource {
  _ScriptedRandom(this._values);
  final List<int> _values;
  final List<int> asked = [];
  int _at = 0;

  @override
  int nextInt(int max) {
    asked.add(max);
    return _values[_at++];
  }
}

void main() {
  group('WeightedPieceSource', () {
    test('should_ignore_later_changes_when_the_caller_mutates_the_list', () {
      // Arrange
      final input = [('a', 1)];
      final source = WeightedPieceSource<String>(input);
      input.add(('b', 100));
      final random = _ScriptedRandom([0]);

      // Act
      final pick = source.next(random);

      // Assert
      expect(pick, 'a');
      expect(random.asked, [1]);
    });

    test('should_pick_by_cumulative_weight_when_random_is_scripted', () {
      // Arrange
      final source = WeightedPieceSource<String>([('a', 3), ('b', 1)]);
      final random = _ScriptedRandom([0, 2, 3]);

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
      final random = _ScriptedRandom([0]);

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
    test('should_ignore_later_changes_when_the_caller_mutates_the_list', () {
      // Arrange
      final input = ['a', 'b'];
      final source = FixedPieceSource<String>(input);
      input
        ..clear()
        ..add('z');
      final random = _ScriptedRandom([]);

      // Act
      final picks = [source.next(random), source.next(random)];

      // Assert
      expect(picks, ['a', 'b']);
      expect(source.remaining, 0);
    });

    test('should_return_pieces_in_order_when_asked_repeatedly', () {
      // Arrange
      final source = FixedPieceSource<int>([5, 6, 7]);
      final random = _ScriptedRandom([]);

      // Act
      final picks = [
        source.next(random),
        source.next(random),
        source.next(random),
      ];

      // Assert
      expect(picks, [5, 6, 7]);
      expect(random.asked, isEmpty);
    });

    test('should_count_down_remaining_when_pieces_are_taken', () {
      // Arrange
      final source = FixedPieceSource<int>([1, 2, 3]);

      // Act
      source.next(_ScriptedRandom([]));

      // Assert
      expect(source.remaining, 2);
    });

    test('should_throw_state_error_when_exhausted', () {
      // Arrange
      final source = FixedPieceSource<int>([1]);
      source.next(_ScriptedRandom([]));

      // Act / Assert
      expect(() => source.next(_ScriptedRandom([])), throwsStateError);
    });
  });
}
