import '../contracts/i_clonable.dart';
import '../contracts/i_random_source.dart';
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
  HexagonBoardBuilder(IGridGeometry geometry, {required int radius})
    : _radius = radius {
    if (radius < 1) {
      throw ArgumentError.value(radius, 'radius', 'must be at least 1');
    }
    _board = Board<TCell>(_hexagon(radius), geometry);
  }

  final int _radius;
  late final Board<TCell> _board;

  @override
  HexagonBoardBuilder<TCell> place(ICoord coord, TCell cell) {
    _board.place(coord, cell);
    return this;
  }

  /// Places [count] cells, each taken from [nextCell], on empty coordinates
  /// chosen with [random]. Only this builder offers it: it is the variants
  /// with a random start (Merge) that need it, so it is not part of
  /// `IBoardBuilder`.
  ///
  /// Throws [ArgumentError] when [count] is negative or exceeds the number of
  /// empty coordinates.
  HexagonBoardBuilder<TCell> scatter(
    int count,
    TCell Function() nextCell,
    IRandomSource random,
  ) {
    final empty = _board.emptyCoords;
    if (count < 0 || count > empty.length) {
      throw ArgumentError.value(
        count,
        'count',
        'must be between 0 and ${empty.length} (radius $_radius)',
      );
    }
    for (var i = 0; i < count; i++) {
      final cell = nextCell();
      final at = empty.removeAt(random.nextInt(empty.length));
      _board.place(at, cell);
    }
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
