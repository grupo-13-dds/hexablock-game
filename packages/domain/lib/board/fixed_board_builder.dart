import '../contracts/i_clonable.dart';
import '../geometry/i_coord.dart';
import '../geometry/i_grid_geometry.dart';
import '../geometry/i_shape.dart';
import '../geometry/shape_cell.dart';
import '../geometry/shape_composite.dart';
import 'board.dart';
import 'i_board_builder.dart';

/// Builds a board from fixed sources: a text layout, not tied to any variant.
///
/// Builder pattern: a concrete builder, used for level figures such as Fit's.
/// The layout has one line per row and whitespace-separated tokens per
/// column. A token `-` is outside the board, `.` is an empty cell and any
/// other token is converted into a cell by the injected function. Blank lines
/// are ignored and each line is trimmed. The grid's geometry says which cell
/// a column and a row stand for, so the same reader serves any kind of grid.
/// Reading a layout from a file belongs to the adapters, not the domain.
///
/// Like `HexagonBoardBuilder`, it checks every placed coordinate against the
/// outline at once and gives each built board its own copies of the cells, so
/// a board never shares a cell with the builder or with another build.
final class FixedBoardBuilder<TCell extends IClonable<TCell>>
    implements IBoardBuilder<TCell> {
  /// Creates a builder from [layout], read on the grid [geometry] describes:
  /// its non-hole tokens become the outline, and [parseCell] turns its cell
  /// tokens into the placed cells.
  factory FixedBoardBuilder(
    IGridGeometry geometry,
    TCell Function(String token) parseCell,
    String layout,
  ) {
    final placed = <ICoord, TCell>{};
    final shape = <ShapeCell>[];
    var row = 0;
    for (final line in layout.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;
      final tokens = trimmed.split(RegExp(r'\s+'));
      for (var column = 0; column < tokens.length; column++) {
        final token = tokens[column];
        if (token == '-') continue;
        final coord = geometry.cellAt(column, row);
        shape.add(ShapeCell(coord));
        if (token != '.') placed[coord] = parseCell(token);
      }
      row++;
    }
    return FixedBoardBuilder._(geometry, ShapeComposite(shape), placed);
  }

  FixedBoardBuilder._(this._geometry, this._outline, this._placed);

  final IGridGeometry _geometry;
  final IShape _outline;
  final Map<ICoord, TCell> _placed;

  /// Puts [cell] at [coord] on the board being built, replacing any cell
  /// there.
  ///
  /// Throws [ArgumentError] when [coord] is outside the layout's outline.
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
