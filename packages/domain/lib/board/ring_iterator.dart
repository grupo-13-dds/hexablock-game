import '../contracts/i_clonable.dart';
import '../geometry/hex_coord.dart';
import '../geometry/i_hex_shape.dart';
import 'i_hex_iterator.dart';

/// Walks the cells at an exact distance around a center.
///
/// Iterator pattern: a concrete iterator. Distance 0 yields the center only and
/// distance 1 its neighbors. Coordinates outside the outline are skipped.
/// Each element is a `(coordinate, cell or null)` pair.
final class RingIterator<TCell extends IClonable<TCell>>
    implements IHexIterator<(HexCoord, TCell?)> {
  /// Creates the iterator around [center] at [distance] over [outline] and a
  /// copy of [cells]; each cell is cloned, so the yielded cells never alias
  /// the caller's.
  RingIterator(
    IHexShape outline,
    Map<HexCoord, TCell> cells,
    HexCoord center,
    int distance,
  ) : _items = _collect(outline, _cloneAll(cells), center, distance);

  final List<(HexCoord, TCell?)> _items;
  int _index = 0;

  @override
  bool hasNext() => _index < _items.length;

  @override
  (HexCoord, TCell?) next() {
    if (!hasNext()) {
      throw StateError('The iterator has no cell left.');
    }
    return _items[_index++];
  }

  static Map<HexCoord, TCell> _cloneAll<TCell extends IClonable<TCell>>(
    Map<HexCoord, TCell> cells,
  ) => {for (final e in cells.entries) e.key: e.value.clone()};

  static List<(HexCoord, TCell?)> _collect<TCell extends IClonable<TCell>>(
    IHexShape outline,
    Map<HexCoord, TCell> cells,
    HexCoord center,
    int distance,
  ) {
    if (distance < 0) {
      throw ArgumentError.value(distance, 'distance', 'must not be negative');
    }
    final ring = <HexCoord>[];
    if (distance == 0) {
      ring.add(center);
    } else {
      var at = center + HexCoord.directions[4].scaled(distance);
      for (final direction in HexCoord.directions) {
        for (var i = 0; i < distance; i++) {
          ring.add(at);
          at = at + direction;
        }
      }
    }
    return [
      for (final coord in ring)
        if (outline.contains(coord)) (coord, cells[coord]),
    ];
  }
}
