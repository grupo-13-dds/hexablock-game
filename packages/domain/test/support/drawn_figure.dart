import 'package:domain/geometry/i_coord.dart';
import 'package:domain/geometry/i_grid_geometry.dart';

/// Reads a figure drawn as text, so a test can show its board at a glance.
///
/// One line per row and whitespace-separated tokens per column: `-` is a
/// hole, any other token is a cell of the figure. [geometry] says which
/// cell column `c` of row `r` stands for. Blank lines are ignored and each
/// line is trimmed. The domain itself never reads text: levels reach it as
/// cells, and reading a file belongs to the adapters.
///
/// Gives back every cell with its token, in reading order.
Map<ICoord, String> drawnTokens(IGridGeometry geometry, String text) {
  final tokens = <ICoord, String>{};
  var row = 0;
  for (final line in text.split('\n')) {
    final trimmed = line.trim();
    if (trimmed.isEmpty) continue;
    final columns = trimmed.split(RegExp(r'\s+'));
    for (var column = 0; column < columns.length; column++) {
      if (columns[column] == '-') continue;
      tokens[geometry.cellAt(column, row)] = columns[column];
    }
    row++;
  }
  return tokens;
}

/// The cells of the figure drawn in [text] (see [drawnTokens]).
List<ICoord> drawnCells(IGridGeometry geometry, String text) =>
    drawnTokens(geometry, text).keys.toList();
