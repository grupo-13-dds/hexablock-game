import 'package:adapters/presenters/cell_key.dart';
import 'package:adapters/presenters/fit/fit_input.dart';
import 'package:adapters/presenters/fit/fit_input_mapper.dart';
import 'package:adapters/presenters/fit/fit_view_model.dart';
import 'package:adapters/presenters/fit/fit_view_model_mapper.dart';
import 'package:adapters/presenters/hex_board_layout.dart';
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
import 'package:domain/variants/fit/fit_placement.dart';
import 'package:domain/variants/fit/fit_state.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:test/test.dart';

const _geometry = HexGeometry();

const _layout = HexBoardLayout();

/// A four-cell figure and a tray of one straight piece whose first cell is
/// off its origin, so a turn moves that cell.
FitState _state() {
  final pieces = [
    Piece<PieceId>(
      ShapeComposite(const [
        ShapeCell(HexCoord(1, 0)),
        ShapeCell(HexCoord(2, 0)),
      ]),
      const PieceId(4),
    ),
  ];
  return FitState(
    board: Board<PieceId>(
      ShapeComposite(const [
        ShapeCell(HexCoord(0, 0)),
        ShapeCell(HexCoord(1, 0)),
        ShapeCell(HexCoord(2, 0)),
        ShapeCell(HexCoord(1, 1)),
      ]),
      _geometry,
    ),
    tray: PieceTray<Piece<PieceId>>(pieces),
    pieces: FixedPieceSource<Piece<PieceId>>(pieces),
    random: const NoRandom(),
  );
}

/// What the Fit screen is shown for [state].
FitViewModel _viewOf(FitState state) =>
    FitViewModelMapper(_layout, turns: _geometry.directions.length).toViewModel(
      MatchSnapshot(
        state: state,
        phase: MatchPhase.playing,
        moves: 0,
        elapsed: Duration.zero,
      ),
    );

/// Where [placement]'s turned piece puts its first footprint cell.
HexCoord _landing(FitPlacement placement, FitState state) => HexCoord.from(
  state.tray.pieces[placement.slot]
      .rotated(placement.rotation)
      .cellsAt(placement.anchor)
      .first,
);

void main() {
  group('FitInputMapper', () {
    test(
      'should_anchor_the_turned_piece_on_the_cell_and_keep_its_turns_when_mapped',
      () {
        // Rule: FIT-05, FIT-06.
        // Arrange
        const mapper = FitInputMapper();

        // Act: turned once, its first cell is (1, -1); dropped on (2, 0).
        final move = mapper.toMove(
          const FitInput(0, CellKey(HexCoord(2, 0)), 1),
          _state(),
        );

        // Assert
        expect(move, FitPlacement(0, const HexCoord(1, 1), rotation: 1));
      },
    );

    test(
      'should_land_the_first_cell_on_the_cell_its_key_names_when_mapped',
      () {
        // Rule: FIT-05, FIT-06.
        // Arrange
        final state = _state();
        final view = _viewOf(state);
        const mapper = FitInputMapper();

        // Act: every turn of the piece dropped on every cell.
        final landed = [
          for (var turns = 0; turns < view.tray[0].length; turns++)
            for (final cell in view.cells)
              _landing(
                mapper.toMove(FitInput(0, cell.key, turns), state),
                state,
              ),
        ];

        // Assert
        expect(
          [for (final coord in landed) _layout.cornersOf(coord)],
          [
            for (var turns = 0; turns < view.tray[0].length; turns++)
              for (final cell in view.cells) cell.polygon.corners,
          ],
        );
      },
    );

    test('should_turn_the_piece_as_the_tray_shows_it_when_mapped', () {
      // Rule: FIT-06.
      // Arrange
      final state = _state();
      final view = _viewOf(state);
      const mapper = FitInputMapper();

      // Act: the first cell of each turn, as the mapper places it on the
      // first board cell.
      final firstCells = [
        for (var turns = 0; turns < view.tray[0].length; turns++)
          _landing(
                mapper.toMove(FitInput(0, view.cells.first.key, turns), state),
                state,
              ) -
              mapper
                  .toMove(FitInput(0, view.cells.first.key, turns), state)
                  .anchor,
      ];

      // Assert: each is the first cell the tray draws for that turn.
      expect(
        [for (final cell in firstCells) _layout.cornersOf(cell)],
        [for (final turned in view.tray[0]) turned.cells.first.corners],
      );
    });
  });
}
