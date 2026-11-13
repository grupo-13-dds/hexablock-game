import '../contracts/i_clonable.dart';
import '../geometry/i_coord.dart';
import '../geometry/i_grid_geometry.dart';
import '../geometry/shape_cell.dart';
import '../geometry/shape_composite.dart';
import 'board.dart';
import 'i_board_builder.dart';

/// Builds a board made of the rings around the grid's origin, out to a
/// radius: a hexagon on a hexagonal grid, a square on a square grid.
///
/// Builder pattern: a concrete builder, shared by every variant whose board
/// is this plain shape (Lines, Merge, later Sort). It knows no grid: the
/// [IGridGeometry] it is given walks the rings. On a hexagonal grid a radius
/// of 1 gives 7 cells, 2 gives 19 and 4 gives 61. The cells are kept in the
/// grid's order (`ICoord.compareTo`), so a seeded game picks the same cells
/// whatever order the rings are walked in.
final class RadialBoardBuilder<TCell extends IClonable<TCell>>
    implements IBoardBuilder<TCell> {
  /// Creates a builder for the board of [radius] rings around the origin of
  /// the grid [geometry] describes.
  ///
  /// Throws [ArgumentError] when [radius] is less than 1.
  RadialBoardBuilder(IGridGeometry geometry, {required int radius}) {
    if (radius < 1) {
      throw ArgumentError.value(radius, 'radius', 'must be at least 1');
    }
    final cells = <ICoord>[
      for (var distance = 0; distance <= radius; distance++)
        ...geometry.ring(geometry.origin, distance),
    ]..sort();
    _board = Board<TCell>(
      ShapeComposite([for (final cell in cells) ShapeCell(cell)]),
      geometry,
    );
  }

  late final Board<TCell> _board;

  @override
  RadialBoardBuilder<TCell> place(ICoord coord, TCell cell) {
    _board.place(coord, cell);
    return this;
  }

  @override
  Board<TCell> build() => _board.clone();
}
