// TEMPORARY(cli): see docs/TEMPORARY.md
import 'package:domain/board/board.dart';
import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/i_coord.dart';

/// Draws hexagonal grids as text for the temporary play tool.
///
/// Every row `r` is indented so the cells form a hex grid: the cell `(q, r)`
/// sits at the column `step * q + step / 2 * r`, where `step` is the (even)
/// width of one cell. Rows are numbered from 1 at the top, and cells from 1 at
/// the left of their row, so the player types what they see; [coordAt] and
/// [positionOf] convert between those numbers and axial coordinates.

/// The cells of [coords] grouped by row: top row first, each left to right.
List<List<HexCoord>> rowsOf(Iterable<ICoord> coords) {
  final rows = <int, List<HexCoord>>{};
  for (final coord in coords) {
    final c = HexCoord.from(coord);
    rows.putIfAbsent(c.r, () => []).add(c);
  }
  final keys = rows.keys.toList()..sort();
  return [for (final r in keys) rows[r]!..sort((a, b) => a.q.compareTo(b.q))];
}

/// The cell at 1-based [row] and [position] among [coords], or null.
HexCoord? coordAt(Iterable<ICoord> coords, int row, int position) {
  final rows = rowsOf(coords);
  if (row < 1 || row > rows.length) return null;
  final cells = rows[row - 1];
  if (position < 1 || position > cells.length) return null;
  return cells[position - 1];
}

/// The 1-based row and position of [coord] among [coords], or null when it
/// isn't one of them.
(int, int)? positionOf(Iterable<ICoord> coords, ICoord coord) {
  final rows = rowsOf(coords);
  for (var i = 0; i < rows.length; i++) {
    final j = rows[i].indexOf(HexCoord.from(coord));
    if (j >= 0) return (i + 1, j + 1);
  }
  return null;
}

/// Draws the cells of [coords] as a grid; [labelAt] gives the text of each.
///
/// Labels are right-aligned in a fixed width (the longest label, at least
/// [minLabelWidth]) so the rows stay aligned. With [numberRows], each row
/// starts with its number and its count of cells; without it, rows have no
/// guide (used for piece footprints).
String renderGrid(
  Iterable<ICoord> coords,
  String Function(HexCoord coord) labelAt, {
  int minLabelWidth = 1,
  bool numberRows = true,
}) {
  final rows = rowsOf(coords);
  if (rows.isEmpty) return '';
  final cells = [for (final row in rows) ...row];
  final labels = {for (final c in cells) c: labelAt(c)};
  var width = minLabelWidth;
  for (final label in labels.values) {
    if (label.length > width) width = label.length;
  }
  final half = (width + 2) ~/ 2;
  final step = half * 2;
  int xOf(HexCoord c) => step * c.q + half * c.r;
  final minX = cells.map(xOf).reduce((a, b) => a < b ? a : b);

  final guides = [
    for (var i = 0; i < rows.length; i++)
      numberRows ? 'row ${i + 1} (1..${rows[i].length})' : '',
  ];
  final guideWidth = guides.map((g) => g.length).reduce(_max);

  final lines = <String>[];
  for (var i = 0; i < rows.length; i++) {
    final text = StringBuffer();
    var at = 0;
    for (final c in rows[i]) {
      final x = xOf(c) - minX;
      text.write(' ' * (x - at));
      text.write(labels[c]!.padLeft(width));
      at = x + width;
    }
    final prefix = numberRows ? '${guides[i].padRight(guideWidth)} | ' : '  ';
    lines.add('$prefix$text');
  }
  return lines.join('\n');
}

/// Draws a whole [board]: empty cells as `.`, filled ones through [label].
String renderBoard<TCell extends IClonable<TCell>>(
  Board<TCell> board,
  String Function(TCell cell) label, {
  int minLabelWidth = 1,
}) => renderGrid(board.outline.cells, (c) {
  final cell = board[c];
  return cell == null ? '.' : label(cell);
}, minLabelWidth: minLabelWidth);

/// Draws the footprint [cells] of a piece around its anchor `(0, 0)`: `#` for
/// a covered cell and `@` for the anchor when the piece covers it.
String renderFootprint(Set<ICoord> cells) => renderGrid(
  cells,
  (c) => c == HexCoord.origin ? '@' : '#',
  numberRows: false,
);

int _max(int a, int b) => a > b ? a : b;
