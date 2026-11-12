import '../geometry/i_coord.dart';
import '../geometry/i_shape.dart';
import 'i_board_iterator.dart';

/// Walks the positions of a ring around a center.
///
/// Iterator pattern: a concrete iterator. The grid's geometry says which
/// positions form the ring and in which order; positions outside the outline
/// are skipped. It yields positions only: a caller asks the board what each
/// one holds.
final class RingIterator implements IBoardIterator<ICoord> {
  /// Creates the iterator over the positions of [ring] that lie inside
  /// [outline], in their order.
  RingIterator(IShape outline, List<ICoord> ring)
    : _items = [
        for (final coord in ring)
          if (outline.contains(coord)) coord,
      ];

  final List<ICoord> _items;
  int _index = 0;

  @override
  bool hasNext() => _index < _items.length;

  @override
  ICoord next() {
    if (!hasNext()) {
      throw StateError('The iterator has no cell left.');
    }
    return _items[_index++];
  }
}
