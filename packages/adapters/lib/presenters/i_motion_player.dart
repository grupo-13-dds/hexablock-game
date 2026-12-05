import 'cell_fill.dart';
import 'cell_key.dart';
import 'cell_transfer.dart';

/// What a screen can animate on its board, one motion at a time.
///
/// Visitor pattern: the visitor of `IBoardMotion`; each motion calls the
/// method for its own kind. The frameworks layer implements it (the app's
/// `BoardMotionPlayer`), so the adapters name no widget. Each method's
/// future completes when the motion is over.
abstract interface class IMotionPlayer {
  /// Fills [cells], landing on each cell.
  Future<void> appear(List<CellFill> cells);

  /// Empties the cells named [cells], which made up [lines] lines (one or
  /// more), so a clear of several lines can be celebrated.
  Future<void> vanish(List<CellKey> cells, int lines);

  /// Moves what each transfer's first cell holds to its second cell.
  Future<void> move(List<CellTransfer> transfers);

  /// Marks the cells named [cells] with a short pulse.
  Future<void> pulse(List<CellKey> cells);

  /// Shows [word] over [cell] for a milestone, leaving the board as it is.
  Future<void> celebrate(CellKey cell, String word);
}
