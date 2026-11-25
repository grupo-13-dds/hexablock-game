import 'dart:math';

import 'package:application/use_cases/match_snapshot.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/geometry/i_direction.dart';
import 'package:domain/variants/merge/merge_state.dart';

import '../../mappers/i_view_model_mapper.dart';
import '../cell_view.dart';
import '../direction_view.dart';
import '../i_board_layout.dart';
import 'merge_view_model.dart';

/// Turns a Merge state into the [MergeViewModel] its screen draws.
///
/// Strategy pattern: the concrete [IViewModelMapper] for Merge. It asks the
/// [IBoardLayout] it is given for every cell's polygon and for where each of
/// the grid's [IDirection]s points on screen, so the same mapper draws Merge
/// on any grid whose layout and directions `main` passes.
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
    final phase = match.phase;
    final board = state.board;
    final cells = board.outline.cells;
    return MergeViewModel(
      cells: [
        for (final cell in cells) CellView(cell, _layout.cornersOf(cell)),
      ],
      tiles: {
        for (final cell in cells)
          if (!board.isEmpty(cell)) cell: board.at(cell).value,
      },
      directions: [
        for (final direction in _directions)
          DirectionView(direction, _vectorOf(direction, cells.first)),
      ],
      score: state.score,
      phase: phase,
    );
  }

  /// Where one step in [direction] goes on screen: from the center of
  /// [from] to the center of the cell one step away.
  Point<double> _vectorOf(IDirection direction, ICoord from) =>
      _centerOf(from + direction.step) - _centerOf(from);

  Point<double> _centerOf(ICoord cell) =>
      CellView(cell, _layout.cornersOf(cell)).center;
}
