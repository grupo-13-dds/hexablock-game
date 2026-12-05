import 'dart:math';

import 'package:application/use_cases/match_snapshot.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/geometry/i_direction.dart';
import 'package:domain/variants/merge/merge_state.dart';

import '../../mappers/i_view_model_mapper.dart';
import '../cell_key.dart';
import '../cell_view.dart';
import '../direction_view.dart';
import '../i_board_layout.dart';
import '../phase_view.dart';
import '../polygon.dart';
import 'merge_view_model.dart';

/// Turns a Merge state into the [MergeViewModel] its screen draws.
///
/// Strategy pattern: the concrete [IViewModelMapper] for Merge. It asks the
/// [IBoardLayout] it is given for every cell's polygon and for where each of
/// the grid's [IDirection]s points on screen, so the same mapper draws Merge
/// on any grid whose layout and directions `main` passes. Each cell is
/// named by its coordinate's key, and the directions are listed in the
/// order they are given, the order `MergeInputMapper` reads a direction
/// index back in.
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
    final cells = board.outline.cells;
    return MergeViewModel(
      cells: [
        for (final cell in cells)
          CellView(CellKey(cell), Polygon(_layout.cornersOf(cell))),
      ],
      tiles: {
        for (final cell in cells)
          if (!board.isEmpty(cell)) CellKey(cell): board.at(cell).value,
      },
      directions: [
        for (var index = 0; index < _directions.length; index++)
          DirectionView(index, _vectorOf(_directions[index], cells.first)),
      ],
      score: state.score,
      elapsed: match.elapsed,
      phase: PhaseView.of(match.phase),
    );
  }

  /// Where one step in [direction] goes on screen: from the center of
  /// [from] to the center of the cell one step away.
  Point<double> _vectorOf(IDirection direction, ICoord from) =>
      _centerOf(from + direction.step) - _centerOf(from);

  Point<double> _centerOf(ICoord cell) =>
      Polygon(_layout.cornersOf(cell)).center;
}
