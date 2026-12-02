import 'cell_key.dart';

/// A board cell to fill with a palette fill, as a motion draws it.
///
/// A value object of the presentation: [cell] names the board cell, as the
/// view model's cells do, and [fill] is the same palette index the view
/// model's fills use.
final class CellFill {
  /// Creates the fill [fill] for the cell named [cell].
  const CellFill(this.cell, this.fill);

  /// The cell to fill.
  final CellKey cell;

  /// The palette index to fill it with.
  final int fill;
}
