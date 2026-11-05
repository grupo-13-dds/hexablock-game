import 'package:domain/board/hex_board.dart';
import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/geometry/hex_coord.dart';

/// Draws hexagonal grids as text for the temporary play tool.
///
/// Every row `r` is indented so the cells form a hex grid: the cell `(q, r)`
/// sits at the column `step * q + step / 2 * r`, where `step` is the (even)
/// width of one cell. Each row starts with a guide that names its `r` and the
/// range of `q` it holds, so the player can type coordinates.

/// Draws the cells of [coords] as a grid; [labelAt] gives the text of each.
///
/// Labels are right-aligned in a fixed width (the longest label, at least
/// [minLabelWidth]) so the rows stay aligned. Coordinates missing from
/// [coords] stay blank.
String renderGrid(
  Iterable<HexCoord> coords,
  String Function(HexCoord coord) labelAt, {
  int minLabelWidth = 1,
}) {
  final cells = coords.toList();
  if (cells.isEmpty) return '';
  final labels = {for (final c in cells) c: labelAt(c)};
  var width = minLabelWidth;
  for (final label in labels.values) {
    if (label.length > width) width = label.length;
  }
  final half = (width + 2) ~/ 2;
  final step = half * 2;
  int xOf(HexCoord c) => step * c.q + half * c.r;

  final minX = cells.map(xOf).reduce((a, b) => a < b ? a : b);
  final rows = <int, List<HexCoord>>{};
  for (final c in cells) {
    rows.putIfAbsent(c.r, () => []).add(c);
  }
  final guides = <int, String>{};
  for (final entry in rows.entries) {
    final qs = entry.value.map((c) => c.q);
    final low = qs.reduce((a, b) => a < b ? a : b);
    final high = qs.reduce((a, b) => a > b ? a : b);
    guides[entry.key] = 'r=${entry.key} q=$low..$high';
  }
  final guideWidth = guides.values.map((g) => g.length).reduce(_max);

  final rowKeys = rows.keys.toList()..sort();
  final lines = <String>[];
  for (final r in rowKeys) {
    final text = StringBuffer();
    var at = 0;
    final sorted = rows[r]!..sort((a, b) => a.q.compareTo(b.q));
    for (final c in sorted) {
      final x = xOf(c) - minX;
      text.write(' ' * (x - at));
      text.write(labels[c]!.padLeft(width));
      at = x + width;
    }
    lines.add('${guides[r]!.padRight(guideWidth)} | $text');
  }
  return lines.join('\n');
}

/// Draws a whole [board]: empty cells as `.`, filled ones through [label].
String renderBoard<TCell extends IClonable<TCell>>(
  HexBoard<TCell> board,
  String Function(TCell cell) label, {
  int minLabelWidth = 1,
}) => renderGrid(board.outline.cells, (c) {
  final cell = board[c];
  return cell == null ? '.' : label(cell);
}, minLabelWidth: minLabelWidth);

/// Draws the footprint [cells] of a piece around its anchor `(0, 0)`: `#` for
/// a covered cell and `@` for the anchor when the piece covers it.
String renderFootprint(Set<HexCoord> cells) =>
    renderGrid(cells, (c) => c == HexCoord.origin ? '@' : '#');

int _max(int a, int b) => a > b ? a : b;
