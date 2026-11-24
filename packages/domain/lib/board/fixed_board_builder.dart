import '../contracts/i_clonable.dart';
import '../geometry/i_coord.dart';
import '../geometry/i_grid_geometry.dart';
import '../geometry/i_shape.dart';
import '../geometry/shape_cell.dart';
import '../geometry/shape_composite.dart';
import 'board.dart';
import 'i_board_builder.dart';

/// Builds a board from fixed sources: the cells of a figure, not tied to any
/// variant.
///
/// Builder pattern: a concrete builder, used for level figures such as Fit's.
/// The figure arrives as the grid's own cells: how a level is written down
/// (a file's format) belongs to the adapters, so the domain never reads
/// text. Cells to start the board with are added with [place].
///
/// Like `RadialBoardBuilder`, it checks every placed coordinate against the
/// outline at once and gives each built board its own copies of the cells, so
/// a board never shares a cell with the builder or with another build.
final class FixedBoardBuilder<TCell extends IClonable<TCell>>
    implements IBoardBuilder<TCell> {
  /// Creates a builder whose outline is exactly [cells], on the grid
  /// [geometry] describes; every cell starts empty.
  ///
  /// Throws [ArgumentError] when [cells] holds a cell twice.
  factory FixedBoardBuilder(IGridGeometry geometry, Iterable<ICoord> cells) {
    final seen = <ICoord>{};
    final shape = <ShapeCell>[];
    for (final cell in cells) {
      if (!seen.add(cell)) {
        throw ArgumentError.value(cell, 'cells', 'holds this cell twice');
      }
      shape.add(ShapeCell(cell));
    }
    return FixedBoardBuilder._(geometry, ShapeComposite(shape), {});
  }

  FixedBoardBuilder._(this._geometry, this._outline, this._placed);

  final IGridGeometry _geometry;
  final IShape _outline;
  final Map<ICoord, TCell> _placed;

  /// Puts [cell] at [coord] on the board being built, replacing any cell
  /// there.
  ///
  /// Throws [ArgumentError] when [coord] is outside the figure.
  @override
  FixedBoardBuilder<TCell> place(ICoord coord, TCell cell) {
    if (!_outline.contains(coord)) {
      throw ArgumentError.value(coord, 'coord', 'is outside the outline');
    }
    _placed[coord] = cell;
    return this;
  }

  /// Returns a new board with a copy of every placed cell.
  @override
  Board<TCell> build() {
    final board = Board<TCell>(_outline, _geometry);
    _placed.forEach((coord, cell) => board.place(coord, cell.clone()));
    return board;
  }
}
