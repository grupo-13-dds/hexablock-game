import 'package:adapters/presenters/cell_key.dart';
import 'package:adapters/presenters/cell_view.dart';

/// The rows of a board, counted from the bottom, for the losing fill: as a
/// block game stacks its blocks to the top when the player loses, the
/// board's rows fill one after another, from the bottom row up.
///
/// A row is every cell whose center is at the same height on screen, so
/// the fill works on any grid the layout draws.
final class BoardFill {
  /// Finds the rows of [cells].
  factory BoardFill(List<CellView> cells) {
    // Lowest on screen first: a larger y is lower.
    final heights = {for (final cell in cells) _heightOf(cell)}.toList()
      ..sort((a, b) => b.compareTo(a));
    return BoardFill._(heights.length, {
      for (final cell in cells) cell.key: heights.indexOf(_heightOf(cell)),
    });
  }

  /// A board with no cells, before any match is lost.
  const BoardFill.none() : rows = 0, _rowOf = const {};

  const BoardFill._(this.rows, this._rowOf);

  /// How many rows the board has.
  final int rows;

  /// Each cell's row, counted from the bottom, by its key.
  final Map<CellKey, int> _rowOf;

  /// A cell's height on screen, rounded so that the cells of one row,
  /// whose centers differ only by rounding, share it.
  static int _heightOf(CellView cell) => (cell.polygon.center.y * 1000).round();

  /// Whether [cell] is filled once the fill has gone [progress] of the way,
  /// from 0 (nothing) to 1 (every row); a cell not on the board never is.
  bool covers(CellKey cell, double progress) =>
      _rowOf.containsKey(cell) && rowOf(cell) < (progress * rows).ceil();

  /// The row of [cell], counted from the bottom; 0 for a cell not on the
  /// board. The fill colors each row by it.
  int rowOf(CellKey cell) => _rowOf[cell] ?? 0;
}
