import '../cell_key.dart';

/// What the player did on the Lines screen: dropped the piece of a tray slot
/// on a board cell.
///
/// Made of what the `LinesViewModel` gave the screen (a slot index and a
/// cell's key), so the screen names no domain type; `LinesInputMapper` turns it into the move.
/// Immutable.
final class LinesInput {
  /// Creates the input of the piece in [slot] dropped with its first
  /// footprint cell on the board cell named [cell].
  const LinesInput(this.slot, this.cell);

  /// The tray slot of the dropped piece.
  final int slot;

  /// The board cell the piece's first footprint cell landed on.
  final CellKey cell;
}
