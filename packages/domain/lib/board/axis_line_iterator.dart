import '../contracts/i_clonable.dart';
import '../geometry/i_axis.dart';
import '../geometry/i_coord.dart';
import '../geometry/i_shape.dart';
import 'i_board_iterator.dart';

/// Walks every line of an outline along each given axis.
///
/// Iterator pattern: a concrete iterator. Each element is one maximal unbroken
/// run of outline coordinates along one axis, ordered along the axis step, as
/// `(coordinate, cell or null)` pairs. On a non-convex outline every unbroken
/// run is its own line, and a single-cell run counts as a line. Lines of the
/// first axis come first, then those of the next; within an axis, lines come
/// in the order of the coordinates they start at.
final class AxisLineIterator<TCell extends IClonable<TCell>>
    implements IBoardIterator<List<(ICoord, TCell?)>> {
  /// Creates the iterator over [outline] and a copy of [cells], along [axes];
  /// each cell is cloned, so the yielded cells never alias the caller's.
  AxisLineIterator(IShape outline, Map<ICoord, TCell> cells, List<IAxis> axes)
    : _lines = _collect(outline, _cloneAll(cells), axes);

  final List<List<(ICoord, TCell?)>> _lines;
  int _index = 0;

  @override
  bool hasNext() => _index < _lines.length;

  @override
  List<(ICoord, TCell?)> next() {
    if (!hasNext()) {
      throw StateError('The iterator has no line left.');
    }
    return _lines[_index++];
  }

  static Map<ICoord, TCell> _cloneAll<TCell extends IClonable<TCell>>(
    Map<ICoord, TCell> cells,
  ) => {for (final e in cells.entries) e.key: e.value.clone()};

  static List<List<(ICoord, TCell?)>> _collect<TCell extends IClonable<TCell>>(
    IShape outline,
    Map<ICoord, TCell> cells,
    List<IAxis> axes,
  ) {
    final coords = outline.cells.toList()..sort();
    final lines = <List<(ICoord, TCell?)>>[];
    for (final axis in axes) {
      for (final start in coords) {
        if (outline.contains(start - axis.step)) continue;
        final line = <(ICoord, TCell?)>[];
        for (var at = start; outline.contains(at); at = at + axis.step) {
          line.add((at, cells[at]));
        }
        lines.add(line);
      }
    }
    return lines;
  }
}
