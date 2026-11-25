import 'package:application/use_cases/match_snapshot.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/variants/lines/lines_state.dart';

import '../../mappers/i_view_model_mapper.dart';
import '../cell_view.dart';
import '../i_board_layout.dart';
import '../phase_view.dart';
import '../piece_view.dart';
import 'lines_view_model.dart';

/// Turns a Lines state into the [LinesViewModel] its screen draws.
///
/// Strategy pattern: the concrete [IViewModelMapper] for Lines. It asks the
/// [IBoardLayout] it is given for every cell's polygon, so the same mapper
/// draws Lines on any grid whose layout `main` passes. The board's cells are
/// listed in the board outline's order, the order `LinesInputMapper` reads
/// a cell index back in. A color is shown as its index in the game's colors,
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
    final cells = board.outline.cells.toList();
    return LinesViewModel(
      cells: _cellViews(cells),
      fills: {
        for (var index = 0; index < cells.length; index++)
          if (!board.isEmpty(cells[index])) index: board.at(cells[index]).index,
      },
      tray: [
        for (final piece in state.tray.pieces)
          PieceView(
            _cellViews(piece.footprint.cells.toList()),
            piece.fill.index,
          ),
      ],
      usedSlots: state.tray.usedSlots,
      score: state.score,
      phase: PhaseView.of(match.phase),
    );
  }

  /// The views of [cells], each named by its place in the list.
  List<CellView> _cellViews(List<ICoord> cells) => [
    for (var index = 0; index < cells.length; index++)
      CellView(index, _layout.cornersOf(cells[index])),
  ];
}
