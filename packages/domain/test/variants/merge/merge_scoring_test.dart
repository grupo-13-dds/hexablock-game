import 'package:domain/engine/events/move_rejected.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/variants/merge/merge_scoring.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/tile_spawned.dart';
import 'package:domain/variants/merge/tiles_merged.dart';
import 'package:test/test.dart';

import 'merge_test_support.dart';

void main() {
  group('MergeScoring', () {
    final scoring = MergeScoring<MergeTile>((tile) => tile.value);
    final state = stateOf({});

    test('should_sum_the_values_produced_when_tiles_merged', () {
      // Rule: MRG-07.
      // Arrange
      final events = [
        TilesMerged<MergeTile>([
          (HexCoord(2, 0), MergeTile(4)),
          (HexCoord(1, 1), MergeTile(16)),
        ]),
      ];

      // Act
      final points = scoring.pointsFor(state, state, events);

      // Assert
      expect(points, 20);
    });

    test('should_score_zero_when_nothing_merged', () {
      // Rule: MRG-07.
      // Arrange
      final events = [
        TileSpawned<MergeTile>(HexCoord.origin, MergeTile(2)),
        const MoveRejected('nothing moves'),
      ];

      // Act
      final points = scoring.pointsFor(state, state, events);

      // Assert
      expect(points, 0);
    });

    test('should_ignore_other_events_when_scoring', () {
      // Rule: MRG-07.
      // Arrange
      final events = [
        TileSpawned<MergeTile>(HexCoord.origin, MergeTile(4)),
        TilesMerged<MergeTile>([(HexCoord(0, 1), MergeTile(8))]),
      ];

      // Act
      final points = scoring.pointsFor(state, state, events);

      // Assert
      expect(points, 8);
    });
  });
}
