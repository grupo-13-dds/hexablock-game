import '../contracts/i_clonable.dart';
import '../geometry/hex_axis.dart';
import '../geometry/hex_coord.dart';
import '../geometry/i_hex_shape_component.dart';
import 'i_hex_iterator.dart';

/// Walks every line of an outline along each given axis.
///
/// Iterator pattern: a concrete iterator. Each element is one maximal unbroken
/// run of outline coordinates along one axis, ordered along the axis step, as
/// `(coordinate, cell or null)` pairs. On a non-convex outline every unbroken
/// run is its own line, and a single-cell run counts as a line. Lines of the
/// first axis come first, then those of the next.
final class AxisLineIterator<TCell extends IClonable<TCell>>
    implements IHexIterator<List<(HexCoord, TCell?)>> {
  /// Creates the iterator over [outline] and a copy of [cells]; each cell is
  /// cloned, so the yielded cells never alias the caller's.
  ///
  /// [axes] defaults to the three standard axes; pass fewer or more to match
  /// the outline.
  AxisLineIterator(
    IHexShapeComponent outline,
    Map<HexCoord, TCell> cells, [
    List<HexAxis> axes = HexAxis.standard,
  ]) : _lines = _collect(outline, _cloneAll(cells), axes);

  final List<List<(HexCoord, TCell?)>> _lines;
  int _index = -1;

  @override
  List<(HexCoord, TCell?)> get current {
    if (_index < 0 || _index >= _lines.length) {
      throw StateError('The iterator is not on a line.');
    }
    return _lines[_index];
  }

  @override
  bool moveNext() {
    if (_index < _lines.length) _index++;
    return _index < _lines.length;
  }

  static Map<HexCoord, TCell> _cloneAll<TCell extends IClonable<TCell>>(
    Map<HexCoord, TCell> cells,
  ) => {for (final e in cells.entries) e.key: e.value.clone()};

  static List<List<(HexCoord, TCell?)>>
  _collect<TCell extends IClonable<TCell>>(
    IHexShapeComponent outline,
    Map<HexCoord, TCell> cells,
    List<HexAxis> axes,
  ) {
    final coords = outline.cells.toList()
      ..sort((a, b) => a.q != b.q ? a.q.compareTo(b.q) : a.r.compareTo(b.r));
    final lines = <List<(HexCoord, TCell?)>>[];
    for (final axis in axes) {
      for (final start in coords) {
        if (outline.contains(start - axis.step)) continue;
        final line = <(HexCoord, TCell?)>[];
        for (var at = start; outline.contains(at); at = at + axis.step) {
          line.add((at, cells[at]));
        }
        lines.add(line);
      }
    }
    return lines;
  }
}
