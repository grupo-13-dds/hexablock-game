import 'package:domain/variants/merge/merge_scoring.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/merge_turn.dart';
import 'package:test/test.dart';

import 'merge_test_support.dart';

/// An empty board after a turn whose merges produced [merged], so the
/// points can only come from the turn's record.
MergeState<MergeTile> _after(List<MergeTile> merged) =>
    stateOf({})..lastTurn = MergeTurn<MergeTile>(merged);

void main() {
  group('MergeScoring', () {
    final scoring = MergeScoring<MergeTile>((tile) => tile.value);
    final before = stateOf({});

    test('should_sum_the_values_produced_when_tiles_merged', () {
      // Rule: MRG-07.
      // Act
      final points = scoring.pointsFor(
        before,
        _after([MergeTile(4), MergeTile(16)]),
      );

      // Assert
      expect(points, 20);
    });

    test('should_score_zero_when_nothing_merged', () {
      // Rule: MRG-07.
      // Act
      final points = scoring.pointsFor(before, _after(const []));

      // Assert
      expect(points, 0);
    });

    test('should_count_every_merge_when_equal_tiles_merged_twice', () {
      // Rule: MRG-07.
      // Act
      final points = scoring.pointsFor(
        before,
        _after([MergeTile(8), MergeTile(8)]),
      );

      // Assert
      expect(points, 16);
    });
  });
}
