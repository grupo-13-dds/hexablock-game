/// A board cell to fill with a palette fill, by index, as a motion draws it.
///
/// A value object of the presentation: [cell] is the cell's index in the
/// view model's cells, and [fill] the same palette index the view model's
/// fills use.
final class CellFill {
  /// Creates the fill [fill] for the cell at [cell].
  const CellFill(this.cell, this.fill);

  /// The cell's index in the view model's cells.
  final int cell;

  /// The palette index to fill it with.
  final int fill;
}
