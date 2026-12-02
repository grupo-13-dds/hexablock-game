import 'package:adapters/presenters/merge/merge_choreographer.dart';
import 'package:adapters/presenters/sound_cue.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/merge/events/tile_spawned.dart';
import 'package:domain/variants/merge/events/tiles_merged.dart';
import 'package:domain/variants/merge/events/tiles_slid.dart';
import 'package:domain/variants/merge/merge_factory.dart';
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
        const factory = MergeFactory(HexGeometry());
        final state = factory.createInitialState(
          factory.createBoardBuilder().build(),
          factory.createPieceSource(),
          1,
        );
        final cells = state.board.outline.cells.toList();
        const a = HexCoord(-1, 0);
        const b = HexCoord(1, 0);
        final choreographer = MergeChoreographer()
          ..onEvent(TilesSlid({a: b}))
          ..onEvent(TilesMerged({b: MergeTile(4)}))
          ..onEvent(TileSpawned(HexCoord.origin, MergeTile(2)));
        final player = FakeMotionPlayer();

        // Act
        final beats = choreographer.takeBeats(state);
        for (final beat in beats) {
          await beat.motion.playOn(player);
        }

        // Assert
        expect(
          [for (final beat in beats) beat.sound],
          [SoundCue.slide, SoundCue.merge, SoundCue.spawn],
        );
        expect(player.log, [
          'move ${cells.indexOf(a)}>${cells.indexOf(b)}',
          'pulse ${cells.indexOf(b)}',
          'appear ${cells.indexOf(HexCoord.origin)}:2',
        ]);
      },
    );
  });
}
