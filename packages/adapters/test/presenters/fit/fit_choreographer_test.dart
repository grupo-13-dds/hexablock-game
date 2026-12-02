import 'package:adapters/presenters/cell_key.dart';
import 'package:adapters/presenters/fit/fit_choreographer.dart';
import 'package:adapters/presenters/sound_cue.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/variants/fit/events/fit_piece_placed.dart';
import 'package:domain/variants/fit/events/fit_slot_refilled.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:test/test.dart';

import '../../support/fake_motion_player.dart';

void main() {
  group('FitChoreographer', () {
    test(
      'should_fill_the_placed_cells_with_the_piece_when_it_is_heard',
      () async {
        // Rule: PAT-10.
        // Arrange: piece 1 placed on two cells, then its slot refilled.
        const placed = [HexCoord(0, 1), HexCoord(1, 1)];
        final choreographer = FitChoreographer()
          ..onEvent(const FitPiecePlaced(1, placed, PieceId(1)))
          ..onEvent(const FitSlotRefilled(1));
        final player = FakeMotionPlayer();

        // Act
        final beats = choreographer.takeBeats();
        for (final beat in beats) {
          await beat.motion.playOn(player);
        }

        // Assert
        expect(
          [for (final beat in beats) beat.sound],
          [SoundCue.place, SoundCue.refill],
        );
        expect(player.log, [
          'appear ${CellKey(placed[0])}:1 ${CellKey(placed[1])}:1',
        ]);
      },
    );
  });
}
