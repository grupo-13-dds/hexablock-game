import '../contracts/i_clonable.dart';
import '../geometry/i_coord.dart';
import '../geometry/i_shape.dart';
import 'i_board_iterator.dart';

/// Walks the cells of a ring around a center.
///
/// Iterator pattern: a concrete iterator. The grid's geometry says which
/// coordinates form the ring and in which order; coordinates outside the
/// outline are skipped. Each element is a `(coordinate, cell or null)` pair.
final class RingIterator<TCell extends IClonable<TCell>>
    implements IBoardIterator<(ICoord, TCell?)> {
  /// Creates the iterator over the coordinates of [ring], in their order,
  /// over [outline] and a copy of [cells]; each cell is cloned, so the
  /// yielded cells never alias the caller's.
  RingIterator(IShape outline, Map<ICoord, TCell> cells, List<ICoord> ring)
    : _items = _collect(outline, _cloneAll(cells), ring);

  final List<(ICoord, TCell?)> _items;
  int _index = 0;

  @override
  bool hasNext() => _index < _items.length;

  @override
  (ICoord, TCell?) next() {
    if (!hasNext()) {
      throw StateError('The iterator has no cell left.');
    }
    return _items[_index++];
  }

  static Map<ICoord, TCell> _cloneAll<TCell extends IClonable<TCell>>(
    Map<ICoord, TCell> cells,
  ) => {for (final e in cells.entries) e.key: e.value.clone()};

  static List<(ICoord, TCell?)> _collect<TCell extends IClonable<TCell>>(
    IShape outline,
    Map<ICoord, TCell> cells,
    List<ICoord> ring,
  ) => [
    for (final coord in ring)
      if (outline.contains(coord)) (coord, cells[coord]),
  ];
}
