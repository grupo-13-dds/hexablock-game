import 'package:application/use_cases/match_snapshot.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/variants/lines/color.dart';
import 'package:domain/variants/lines/lines_state.dart';

import '../../mappers/i_view_model_mapper.dart';
import '../cell_view.dart';
import '../i_board_layout.dart';
import '../piece_view.dart';
import 'lines_view_model.dart';

/// Turns a Lines state into the [LinesViewModel] its screen draws.
///
/// Strategy pattern: the concrete [IViewModelMapper] for Lines. It asks the
/// [IBoardLayout] it is given for every cell's polygon, so the same mapper
/// draws Lines on any grid whose layout `main` passes.
final class LinesViewModelMapper
    implements IViewModelMapper<LinesState, LinesViewModel> {
  /// Creates the mapper that draws cells with [_layout].
  const LinesViewModelMapper(this._layout);

  final IBoardLayout _layout;

  @override
  LinesViewModel toViewModel(MatchSnapshot<LinesState> match) {
    final state = match.state;
    final phase = match.phase;
    final board = state.board;
    return LinesViewModel(
      cells: [for (final cell in board.outline.cells) _cellView(cell)],
      fills: {
        for (final cell in board.outline.cells)
          if (!board.isEmpty(cell)) cell: board.at(cell),
      },
      tray: [
        for (final piece in state.tray.pieces)
          PieceView<Color>([
            for (final cell in piece.footprint.cells) _cellView(cell),
          ], piece.fill),
      ],
      usedSlots: state.tray.usedSlots,
      score: state.score,
      phase: phase,
    );
  }

  CellView _cellView(ICoord cell) => CellView(cell, _layout.cornersOf(cell));
}
