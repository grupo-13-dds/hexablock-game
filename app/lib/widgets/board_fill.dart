import 'package:adapters/presenters/cell_key.dart';
import 'package:adapters/presenters/cell_view.dart';
import 'package:flutter/painting.dart';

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
  const BoardFill.none() : _rows = 0, _rowOf = const {};

  const BoardFill._(this._rows, this._rowOf);

  /// How many rows the board has.
  final int _rows;

  /// Each cell's row, counted from the bottom, by its key.
  final Map<CellKey, int> _rowOf;

  /// A cell's height on screen, rounded so that the cells of one row,
  /// whose centers differ only by rounding, share it.
  static int _heightOf(CellView cell) => (cell.polygon.center.y * 1000).round();

  /// How many rows, counted from the bottom, are filled once the fill has
  /// gone [progress] of the way, from 0 (none) to 1 (every row). The screen
  /// repaints the board only when this number changes.
  int filledRows(double progress) => (progress * _rows).ceil();

  /// The color [cell] shows once the bottom [filledRows] rows are filled:
  /// [rowColor] of its row, counted from the bottom, once its row is one of
  /// them, and [unfilled] before that or for a cell not on the board.
  Color colorOf(
    CellKey cell,
    int filledRows, {
    required Color unfilled,
    required Color Function(int row) rowColor,
  }) => switch (_rowOf[cell]) {
    final row? when row < filledRows => rowColor(row),
    _ => unfilled,
  };
}
