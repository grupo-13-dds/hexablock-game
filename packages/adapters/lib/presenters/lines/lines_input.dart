/// What the player did on the Lines screen: dropped the piece of a tray slot
/// on a board cell.
///
/// Made of the indexes the `LinesViewModel` gave the screen, so the screen
/// names no domain type; `LinesInputMapper` turns it into the move.
/// Immutable.
final class LinesInput {
  /// Creates the input of the piece in [slot] dropped with its first
  /// footprint cell on the board cell at [cell].
  const LinesInput(this.slot, this.cell);

  /// The tray slot of the dropped piece.
  final int slot;

  /// The index, in the view model's cells, of the cell the piece's first
  /// footprint cell landed on.
  final int cell;
}
