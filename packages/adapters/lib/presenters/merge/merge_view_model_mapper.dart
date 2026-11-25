import 'dart:math';

import 'package:application/use_cases/match_snapshot.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/geometry/i_direction.dart';
import 'package:domain/variants/merge/merge_state.dart';

import '../../mappers/i_view_model_mapper.dart';
import '../cell_view.dart';
import '../direction_view.dart';
import '../i_board_layout.dart';
import '../phase_view.dart';
import 'merge_view_model.dart';

/// Turns a Merge state into the [MergeViewModel] its screen draws.
///
/// Strategy pattern: the concrete [IViewModelMapper] for Merge. It asks the
/// [IBoardLayout] it is given for every cell's polygon and for where each of
/// the grid's [IDirection]s points on screen, so the same mapper draws Merge
/// on any grid whose layout and directions `main` passes. The cells are
/// listed in the board outline's order and the directions in the order they
/// are given, the order `MergeInputMapper` reads a direction index back in.
final class MergeViewModelMapper
    implements IViewModelMapper<MergeState, MergeViewModel> {
  /// Creates the mapper that draws cells with [_layout] and offers the
  /// slides along [directions] (copied).
  MergeViewModelMapper(this._layout, List<IDirection> directions)
    : _directions = List.unmodifiable(directions);

  final IBoardLayout _layout;
  final List<IDirection> _directions;

  @override
  MergeViewModel toViewModel(MatchSnapshot<MergeState> match) {
    final state = match.state;
    final board = state.board;
    final cells = board.outline.cells.toList();
    return MergeViewModel(
      cells: [
        for (var index = 0; index < cells.length; index++)
          CellView(index, _layout.cornersOf(cells[index])),
      ],
      tiles: {
        for (var index = 0; index < cells.length; index++)
          if (!board.isEmpty(cells[index])) index: board.at(cells[index]).value,
      },
      directions: [
        for (var index = 0; index < _directions.length; index++)
          DirectionView(index, _vectorOf(_directions[index], cells.first)),
      ],
      score: state.score,
      phase: PhaseView.of(match.phase),
    );
  }

  /// Where one step in [direction] goes on screen: from the center of
  /// [from] to the center of the cell one step away.
  Point<double> _vectorOf(IDirection direction, ICoord from) =>
      _centerOf(from + direction.step) - _centerOf(from);

  Point<double> _centerOf(ICoord cell) =>
      CellView(0, _layout.cornersOf(cell)).center;
}
