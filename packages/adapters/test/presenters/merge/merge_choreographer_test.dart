import 'package:adapters/presenters/cell_key.dart';
import 'package:adapters/presenters/merge/merge_choreographer.dart';
import 'package:adapters/presenters/sound_cue.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/variants/merge/events/target_reached.dart';
import 'package:domain/variants/merge/events/tile_spawned.dart';
import 'package:domain/variants/merge/events/tiles_merged.dart';
import 'package:domain/variants/merge/events/tiles_slid.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:test/test.dart';

import '../../support/fake_motion_player.dart';

void main() {
  group('MergeChoreographer', () {
    test(
      'should_give_one_beat_per_event_in_order_when_a_slide_is_heard',
      () async {
        // Rule: PAT-10.
        // Arrange
        const a = HexCoord(-1, 0);
        const b = HexCoord(1, 0);
        final choreographer = MergeChoreographer()
          ..onEvent(TilesSlid({a: b}))
          ..onEvent(TilesMerged({b: MergeTile(4)}))
          ..onEvent(TileSpawned(HexCoord.origin, MergeTile(2)));
        final player = FakeMotionPlayer();

        // Act
        final beats = choreographer.takeBeats();
        for (final beat in beats) {
          await beat.motion.playOn(player);
        }

        // Assert
        expect(
          [for (final beat in beats) beat.sound],
          [
            MergeChoreographer.slide,
            MergeChoreographer.merge,
            MergeChoreographer.spawn,
          ],
        );
        expect(player.log, [
          'move ${CellKey(a)}>${CellKey(b)}',
          'appear ${CellKey(b)}:4',
          'appear ${CellKey(HexCoord.origin)}:2',
        ]);
      },
    );

    test(
      'should_celebrate_the_target_without_a_sound_when_merge_makes_it',
      () async {
        // Rule: MRG-08.
        // Arrange
        const at = HexCoord(1, 0);
        final choreographer = MergeChoreographer()
          ..onEvent(TargetReached(at, MergeTile(2048)));
        final player = FakeMotionPlayer();

        // Act
        final beats = choreographer.takeBeats();
        for (final beat in beats) {
          await beat.motion.playOn(player);
        }

        // Assert
        expect([for (final beat in beats) beat.sound], [SoundCue.silence]);
        expect(player.log, ['celebrate ${CellKey(at)} 2048!']);
      },
    );
  });
}
