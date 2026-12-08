import 'package:application/use_cases/match_snapshot.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/variants/lines/lines_state.dart';

import '../../mappers/i_view_model_mapper.dart';
import '../cell_key.dart';
import '../cell_view.dart';
import '../i_board_layout.dart';
import '../phase_view.dart';
import '../polygon.dart';
import '../piece_view.dart';
import 'lines_view_model.dart';

/// Turns a Lines state into the [LinesViewModel] its screen draws.
///
/// Strategy pattern: the concrete [IViewModelMapper] for Lines. It asks the
/// [IBoardLayout] it is given for every cell's polygon, so the same mapper
/// draws Lines on any grid whose layout `main` passes. Each board cell is
/// named by its coordinate's key, which `LinesInputMapper` reads back. A
/// color is shown as its index in the game's colors,
/// so the screen's palette lists them in that order.
final class LinesViewModelMapper
    implements IViewModelMapper<LinesState, LinesViewModel> {
  /// Creates the mapper that draws cells with [_layout].
  const LinesViewModelMapper(this._layout);

  final IBoardLayout _layout;

  @override
  LinesViewModel toViewModel(MatchSnapshot<LinesState> match) {
    final state = match.state;
    final board = state.board;
    return LinesViewModel(
      cells: [
        for (final cell in board.outline.cells)
          CellView(CellKey(cell), _polygonOf(cell)),
      ],
      fills: {
        for (final cell in board.outline.cells)
          if (!board.isEmpty(cell)) CellKey(cell): board.at(cell).index,
      },
      tray: [
        for (final piece in state.tray.pieces)
          PieceView([
            for (final cell in piece.footprint.cells) _polygonOf(cell),
          ], piece.fill.index),
      ],
      usedSlots: state.tray.usedSlots,
      score: state.score,
      streak: state.streak,
      elapsed: match.elapsed,
      phase: PhaseView.of(match.phase),
    );
  }

  /// The polygon [cell] is drawn with.
  Polygon _polygonOf(ICoord cell) => Polygon(_layout.cornersOf(cell));
}
