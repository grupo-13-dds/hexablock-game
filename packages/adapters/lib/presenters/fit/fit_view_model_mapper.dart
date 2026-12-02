import 'package:application/use_cases/match_snapshot.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/variants/fit/fit_state.dart';

import '../../mappers/i_view_model_mapper.dart';
import '../cell_key.dart';
import '../cell_view.dart';
import '../i_board_layout.dart';
import '../phase_view.dart';
import '../polygon.dart';
import '../piece_view.dart';
import 'fit_view_model.dart';

/// Turns a Fit state into the [FitViewModel] its screen draws.
///
/// Strategy pattern: the concrete [IViewModelMapper] for Fit. It asks the
/// [IBoardLayout] it is given for every cell's polygon, and turns each tray
/// piece with the domain's own rotation, so the same mapper draws Fit on any
/// grid whose layout and number of turns `main` passes. The figure's cells
/// are listed in the board outline's order, and turn `n` of a piece is the
/// piece rotated `n` steps: the order and the rotation `FitInputMapper`
/// reads an input back with. A piece is shown by its number.
final class FitViewModelMapper
    implements IViewModelMapper<FitState, FitViewModel> {
  /// Creates the mapper that draws cells with [_layout] and offers each
  /// piece in [turns] turns: one per direction of the grid, six on the hex
  /// grid (FIT-06).
  const FitViewModelMapper(this._layout, {required int turns}) : _turns = turns;

  final IBoardLayout _layout;
  final int _turns;

  @override
  FitViewModel toViewModel(MatchSnapshot<FitState> match) {
    final state = match.state;
    final board = state.board;
    return FitViewModel(
      cells: [
        for (final cell in board.outline.cells)
          CellView(CellKey(cell), _polygonOf(cell)),
      ],
      fills: {
        for (final cell in board.outline.cells)
          if (!board.isEmpty(cell)) CellKey(cell): board.at(cell).value,
      },
      tray: [
        for (final piece in state.tray.pieces)
          [
            for (var turn = 0; turn < _turns; turn++)
              PieceView([
                for (final cell in piece.rotated(turn).footprint.cells)
                  _polygonOf(cell),
              ], piece.fill.value),
          ],
      ],
      usedSlots: state.tray.usedSlots,
      moves: match.moves,
      elapsed: match.elapsed,
      stars: state.score,
      phase: PhaseView.of(match.phase),
    );
  }

  /// The polygon [cell] is drawn with.
  Polygon _polygonOf(ICoord cell) => Polygon(_layout.cornersOf(cell));
}
