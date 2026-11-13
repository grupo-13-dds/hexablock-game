import '../geometry/i_axis.dart';
import '../geometry/i_coord.dart';
import '../geometry/i_shape.dart';
import 'i_board_iterator.dart';

/// Walks every line of an outline along each given axis.
///
/// Iterator pattern: a concrete iterator. Each element is one maximal unbroken
/// run of outline positions along one axis, ordered along the axis step. On a
/// non-convex outline every unbroken run is its own line, and a single-cell
/// run counts as a line. Lines of the first axis come first, then those of
/// the next; within an axis, lines come in the order the outline lists the
/// positions they start at (`IShape.cells`). It yields positions only: a caller asks the board what each one
/// holds.
final class AxisLineIterator implements IBoardIterator<List<ICoord>> {
  /// Creates the iterator over the lines of [outline] along [axes].
  AxisLineIterator(IShape outline, List<IAxis> axes)
    : _lines = _collect(outline, axes);

  final List<List<ICoord>> _lines;
  int _index = 0;

  @override
  bool hasNext() => _index < _lines.length;

  @override
  List<ICoord> next() {
    if (!hasNext()) {
      throw StateError('The iterator has no line left.');
    }
    return _lines[_index++];
  }

  static List<List<ICoord>> _collect(IShape outline, List<IAxis> axes) {
    final coords = outline.cells.toList();
    final lines = <List<ICoord>>[];
    for (final axis in axes) {
      for (final start in coords) {
        if (outline.contains(start - axis.step)) continue;
        final line = <ICoord>[];
        for (var at = start; outline.contains(at); at = at + axis.step) {
          line.add(at);
        }
        lines.add(line);
      }
    }
    return lines;
  }
}
