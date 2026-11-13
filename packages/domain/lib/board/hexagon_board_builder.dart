import '../contracts/i_clonable.dart';
import '../geometry/shape_composite.dart';
import '../geometry/shape_cell.dart';
import '../geometry/hex_coord.dart';
import '../geometry/i_coord.dart';
import '../geometry/i_grid_geometry.dart';
import 'board.dart';
import 'i_board_builder.dart';

/// Builds a board whose outline is a plain hexagon.
///
/// Builder pattern: a concrete builder, shared by every variant whose board is
/// a plain hexagon (Lines, Merge, later Sort). A radius of 1 gives 7 cells, 2
/// gives 19 and 4 gives 61.
final class HexagonBoardBuilder<TCell extends IClonable<TCell>>
    implements IBoardBuilder<TCell> {
  /// Creates a builder for a hexagon of [radius] rings around the origin,
  /// on the grid [geometry] describes.
  ///
  /// Throws [ArgumentError] when [radius] is less than 1.
  HexagonBoardBuilder(IGridGeometry geometry, {required int radius}) {
    if (radius < 1) {
      throw ArgumentError.value(radius, 'radius', 'must be at least 1');
    }
    _board = Board<TCell>(_hexagon(radius), geometry);
  }

  late final Board<TCell> _board;

  @override
  HexagonBoardBuilder<TCell> place(ICoord coord, TCell cell) {
    _board.place(coord, cell);
    return this;
  }

  @override
  Board<TCell> build() => _board.clone();

  static ShapeComposite _hexagon(int radius) {
    final cells = <ShapeCell>[];
    for (var q = -radius; q <= radius; q++) {
      for (var r = -radius; r <= radius; r++) {
        if ((-q - r).abs() <= radius) cells.add(ShapeCell(HexCoord(q, r)));
      }
    }
    return ShapeComposite(cells);
  }
}
