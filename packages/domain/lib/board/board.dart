import '../contracts/i_clonable.dart';
import '../geometry/i_axis.dart';
import '../geometry/i_coord.dart';
import '../geometry/i_grid_geometry.dart';
import '../geometry/i_shape.dart';
import 'axis_line_iterator.dart';
import 'i_board_iterator.dart';
import 'ring_iterator.dart';

/// The cells placed on an outline.
///
/// Iterator pattern: the aggregate. Its iterators walk positions worked out
/// from the outline when they are created, so a board changed mid-walk never
/// breaks a walk; a caller reads what a position holds with [isEmpty] and
/// [at]. Prototype
/// pattern: implements [IClonable]. The board is
/// mutable; its outline is an immutable shape, so any shape can back a board.
/// It knows no kind of grid: it holds coordinates as [ICoord] and asks the
/// [IGridGeometry] it was built with how a ring is walked.
final class Board<TCell extends IClonable<TCell>>
    implements IClonable<Board<TCell>> {
  /// Creates an empty board on [outline], on the grid [_geometry] describes.
  Board(this.outline, this._geometry);

  /// The shape of the board; only its coordinates can hold cells.
  final IShape outline;

  final IGridGeometry _geometry;

  final Map<ICoord, TCell> _cells = {};

  /// The cell at [coord]. A position has a cell only when it is inside the
  /// outline and not empty, so ask [contains] and [isEmpty] first: outside
  /// the outline [isEmpty] is false too, and there is still no cell.
  ///
  /// Throws [StateError] when [coord] holds no cell.
  TCell at(ICoord coord) =>
      _cells[coord] ?? (throw StateError('$coord holds no cell.'));

  /// Puts [cell] at [coord], replacing any cell there.
  ///
  /// Throws [ArgumentError] when [coord] is outside the outline.
  void place(ICoord coord, TCell cell) {
    if (!outline.contains(coord)) {
      throw ArgumentError.value(coord, 'coord', 'is outside the outline');
    }
    _cells[coord] = cell;
  }

  /// Takes out the cell at [coord]; nothing happens when there was none.
  void remove(ICoord coord) {
    _cells.remove(coord);
  }

  /// Whether [coord] is inside the outline and holds no cell.
  bool isEmpty(ICoord coord) =>
      outline.contains(coord) && !_cells.containsKey(coord);

  /// Whether [coord] is inside the outline.
  bool contains(ICoord coord) => outline.contains(coord);

  /// The outline coordinates that hold no cell.
  List<ICoord> get emptyCoords => [
    for (final coord in outline.cells)
      if (!_cells.containsKey(coord)) coord,
  ];

  /// The number of placed cells.
  int get cellCount => _cells.length;

  /// Walks the positions of every line of the outline along [axes].
  IBoardIterator<List<ICoord>> axisLines(List<IAxis> axes) =>
      AxisLineIterator(outline, axes);

  /// Walks the positions of the outline at [distance] from [center], in the
  /// order the grid's geometry walks a ring.
  ///
  /// Throws [ArgumentError] when [distance] is negative.
  IBoardIterator<ICoord> ring(ICoord center, int distance) =>
      RingIterator(outline, _geometry.ring(center, distance));

  /// Returns an independent board on a copy of the outline.
  ///
  /// Every cell is cloned through the `TCell extends IClonable<TCell>` bound,
  /// because a mutable cell shared between two boards would change in both.
  @override
  Board<TCell> clone() {
    final copy = Board<TCell>(outline.clone(), _geometry);
    for (final entry in _cells.entries) {
      copy._cells[entry.key] = entry.value.clone();
    }
    return copy;
  }
}
