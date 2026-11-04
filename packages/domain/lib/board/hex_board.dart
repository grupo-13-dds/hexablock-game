import '../contracts/i_clonable.dart';
import '../geometry/hex_axis.dart';
import '../geometry/hex_coord.dart';
import '../geometry/i_hex_shape_component.dart';
import 'axis_line_iterator.dart';
import 'ring_iterator.dart';

/// The cells placed on an outline.
///
/// Iterator pattern: the aggregate, which creates its iterators over a copy of
/// its cells (D-29). Prototype pattern: implements [IClonable]. The board is
/// mutable; its outline is an immutable shape, so any shape can back a board.
final class HexBoard<TCell extends Object>
    implements IClonable<HexBoard<TCell>> {
  /// Creates an empty board on [outline].
  HexBoard(this.outline);

  /// The shape of the board; only its coordinates can hold cells.
  final IHexShapeComponent outline;

  final Map<HexCoord, TCell> _cells = {};

  /// The cell at [coord], or null when empty or outside the outline.
  TCell? operator [](HexCoord coord) => _cells[coord];

  /// Puts [cell] at [coord], replacing any cell there.
  ///
  /// Throws [ArgumentError] when [coord] is outside the outline.
  void place(HexCoord coord, TCell cell) {
    if (!outline.contains(coord)) {
      throw ArgumentError.value(coord, 'coord', 'is outside the outline');
    }
    _cells[coord] = cell;
  }

  /// Takes out and returns the cell at [coord], or null when there was none.
  TCell? remove(HexCoord coord) => _cells.remove(coord);

  /// Whether [coord] is inside the outline and holds no cell.
  bool isEmpty(HexCoord coord) =>
      outline.contains(coord) && !_cells.containsKey(coord);

  /// Whether [coord] is inside the outline.
  bool contains(HexCoord coord) => outline.contains(coord);

  /// The outline coordinates that hold no cell.
  List<HexCoord> get emptyCoords => [
    for (final coord in outline.cells)
      if (!_cells.containsKey(coord)) coord,
  ];

  /// The number of placed cells.
  int get cellCount => _cells.length;

  /// Walks every line along [axes] over a copy of this board.
  AxisLineIterator<TCell> axisLines([List<HexAxis> axes = HexAxis.standard]) =>
      AxisLineIterator<TCell>(outline, _copyCells(), axes);

  /// Walks the cells at [distance] from [center] over a copy of this board.
  RingIterator<TCell> ring(HexCoord center, int distance) =>
      RingIterator<TCell>(outline, _copyCells(), center, distance);

  /// Returns an independent board on the same outline.
  ///
  /// The outline is immutable, so it is shared. Cells that are [IClonable] are
  /// cloned, because a mutable cell shared between two boards would change in
  /// both; other cells are copied by reference, because they are assumed
  /// immutable.
  @override
  HexBoard<TCell> clone() {
    final copy = HexBoard<TCell>(outline);
    copy._cells.addAll(_copyCells());
    return copy;
  }

  Map<HexCoord, TCell> _copyCells() => {
    for (final entry in _cells.entries)
      entry.key: entry.value is IClonable<Object?>
          ? (entry.value as IClonable<Object?>).clone() as TCell
          : entry.value,
  };
}
