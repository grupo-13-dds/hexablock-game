import 'package:adapters/presenters/cell_key.dart';
import 'package:adapters/presenters/lines/lines_choreographer.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/variants/lines/piece_color.dart';
import 'package:domain/variants/lines/events/lines_cleared.dart';
import 'package:domain/variants/lines/events/lines_piece_placed.dart';
import 'package:domain/variants/lines/events/tray_refilled.dart';
import 'package:test/test.dart';

import '../../support/fake_motion_player.dart';

void main() {
  group('LinesChoreographer', () {
    test(
      'should_give_one_beat_per_event_in_order_when_a_move_is_heard',
      () async {
        // Rule: PAT-10.
        // Arrange
        const at = CellKey(HexCoord.origin);
        final choreographer = LinesChoreographer()
          ..onEvent(
            const LinesPiecePlaced(0, [HexCoord.origin], PieceColor.blue),
          )
          ..onEvent(const LinesCleared(2, [HexCoord.origin]))
          ..onEvent(const TrayRefilled());
        final player = FakeMotionPlayer();

        // Act
        final beats = choreographer.takeBeats();
        for (final beat in beats) {
          await beat.motion.playOn(player);
        }

        // Assert: the fill is the piece's, two lines are a combo the clear
        // carries, and the refill only sounds; the events are taken once.
        expect(
          [for (final b in beats) b.sound],
          [
            LinesChoreographer.place,
            LinesChoreographer.combo,
            LinesChoreographer.refill,
          ],
        );
        expect(player.log, [
          'appear $at:${PieceColor.blue.index}',
          'vanish $at lines:2',
        ]);
        expect(choreographer.takeBeats(), isEmpty);
      },
    );
  });
}
