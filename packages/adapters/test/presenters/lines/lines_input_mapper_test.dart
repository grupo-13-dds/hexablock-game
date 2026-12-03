import 'package:adapters/presenters/cell_key.dart';
import 'package:adapters/presenters/hex_board_layout.dart';
import 'package:adapters/presenters/lines/lines_input.dart';
import 'package:adapters/presenters/lines/lines_input_mapper.dart';
import 'package:adapters/presenters/lines/lines_view_model_mapper.dart';
import 'package:application/use_cases/match_snapshot.dart';
import 'package:domain/board/board.dart';
import 'package:domain/engine/no_random.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/geometry/shape_cell.dart';
import 'package:domain/geometry/shape_composite.dart';
import 'package:domain/shared/fixed_piece_source.dart';
import 'package:domain/shared/piece.dart';
import 'package:domain/shared/piece_tray.dart';
import 'package:domain/variants/lines/piece_color.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';
import 'package:test/test.dart';

/// A piece over [cells], in that order: the first is the one a drop lands.
Piece<PieceColor> _piece(List<HexCoord> cells, PieceColor fill) =>
    Piece<PieceColor>(
      ShapeComposite([for (final c in cells) ShapeCell(c)]),
      fill,
    );

/// A four-cell board and a tray of two pieces, the second one's first cell
/// off its origin.
LinesState _state() {
  final pieces = [
    _piece(const [HexCoord(0, 0), HexCoord(1, 0)], PieceColor.red),
    _piece(const [HexCoord(1, 0), HexCoord(1, 1)], PieceColor.blue),
  ];
  return LinesState(
    board: Board<PieceColor>(
      ShapeComposite(const [
        ShapeCell(HexCoord(0, 0)),
        ShapeCell(HexCoord(1, 0)),
        ShapeCell(HexCoord(2, 0)),
        ShapeCell(HexCoord(0, 1)),
      ]),
      const HexGeometry(),
    ),
    tray: PieceTray<Piece<PieceColor>>(pieces),
    pieces: FixedPieceSource<Piece<PieceColor>>(pieces),
    random: const NoRandom(),
  );
}

void main() {
  group('LinesInputMapper', () {
    test(
      'should_anchor_the_piece_so_its_first_cell_lands_on_the_cell_when_mapped',
      () {
        // Rule: LIN-04.
        // Arrange
        const mapper = LinesInputMapper();

        // Act: the piece of slot 1 dropped on (2, 0).
        final move = mapper.toMove(
          const LinesInput(1, CellKey(HexCoord(2, 0))),
          _state(),
        );

        // Assert
        expect(move, PlacePiece(1, const HexCoord(1, 0)));
      },
    );

    test(
      'should_land_the_first_cell_on_the_cell_drawn_at_the_index_when_mapped',
      () {
        // Rule: LIN-04.
        // Arrange
        const layout = HexBoardLayout();
        final state = _state();
        final view = const LinesViewModelMapper(layout).toViewModel(
          MatchSnapshot(
            state: state,
            phase: MatchPhase.playing,
            moves: 0,
            elapsed: Duration.zero,
          ),
        );

        // Act
        final landed = [
          for (final cell in view.cells)
            state.tray.pieces[1]
                .cellsAt(
                  const LinesInputMapper()
                      .toMove(LinesInput(1, cell.key), state)
                      .anchor,
                )
                .first,
        ];

        // Assert
        expect(
          [for (final coord in landed) layout.cornersOf(coord)],
          [for (final cell in view.cells) cell.polygon.corners],
        );
      },
    );
  });
}
