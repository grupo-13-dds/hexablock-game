import '../cell_key.dart';

/// What the player did on the Fit screen: dropped the piece of a tray slot,
/// turned some steps, on a figure cell.
///
/// Made of what the `FitViewModel` gave the screen (slot and turn indexes
/// and a cell's key), so the screen names no domain type; `FitInputMapper` turns it into the placement.
/// Immutable.
final class FitInput {
  /// Creates the input of the piece in [slot], turned [turns] steps,
  /// dropped with its first footprint cell on the figure cell named [cell].
  const FitInput(this.slot, this.cell, this.turns);

  /// The tray slot of the dropped piece.
  final int slot;

  /// The figure cell the turned piece's first footprint cell landed on.
  final CellKey cell;

  /// How many steps the piece was turned: the index of the turn the tray
  /// showed (FIT-06). Turning is not a move (FIT-10).
  final int turns;
}
