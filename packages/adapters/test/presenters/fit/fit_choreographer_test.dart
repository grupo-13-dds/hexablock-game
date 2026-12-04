import 'package:adapters/presenters/fit/fit_choreographer.dart';
import 'package:adapters/presenters/sound_cue.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/geometry/shape_cell.dart';
import 'package:domain/geometry/shape_composite.dart';
import 'package:domain/shared/piece.dart';
import 'package:domain/variants/fit/events/fit_piece_placed.dart';
import 'package:domain/variants/fit/events/fit_slot_refilled.dart';
import 'package:domain/variants/fit/fit_factory.dart';
import 'package:domain/variants/fit/fit_level.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:domain/variants/fit/star_brackets.dart';
import 'package:test/test.dart';

import '../../support/fake_motion_player.dart';

Piece<PieceId> _pair(int id) => Piece<PieceId>(
  ShapeComposite([for (var q = 0; q < 2; q++) ShapeCell(HexCoord(q, 0))]),
  PieceId(id),
);

void main() {
  group('FitChoreographer', () {
    test(
      'should_fill_the_placed_cells_with_the_piece_when_it_is_heard',
      () async {
        // Rule: PAT-10.
        // Arrange: the board after the move holds piece 1 on two cells.
        final level = FitLevel(
          id: LevelId('choreographer-test'),
          figure: const [
            HexCoord(0, 0),
            HexCoord(1, 0),
            HexCoord(0, 1),
            HexCoord(1, 1),
          ],
          pieces: [_pair(0), _pair(1)],
          brackets: StarBrackets(
            minimumMoves: 2,
            secondMoveLimit: 3,
            firstTimeLimit: const Duration(seconds: 30),
            secondTimeLimit: const Duration(seconds: 60),
          ),
        );
        final factory = FitFactory(level, const HexGeometry());
        final state = factory.createInitialState(
          factory.createBoardBuilder().build(),
          factory.createPieceSource(),
          1,
        );
        const placed = [HexCoord(0, 1), HexCoord(1, 1)];
        for (final cell in placed) {
          state.board.place(cell, const PieceId(1));
        }
        final cells = state.board.outline.cells.toList();
        final choreographer = FitChoreographer()
          ..onEvent(const FitPiecePlaced(1, placed))
          ..onEvent(const FitSlotRefilled(1));
        final player = FakeMotionPlayer();

        // Act
        final beats = choreographer.takeBeats(state);
        for (final beat in beats) {
          await beat.motion.playOn(player);
        }

        // Assert
        expect(
          [for (final beat in beats) beat.sound],
          [SoundCue.place, SoundCue.refill],
        );
        expect(player.log, [
          'appear ${cells.indexOf(placed[0])}:1 ${cells.indexOf(placed[1])}:1',
        ]);
      },
    );
  });
}
