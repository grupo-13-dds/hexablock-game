import 'cell_key.dart';

/// What sits on one board cell moving to another.
///
/// A value object of the presentation: [from] and [to] name board cells, as
/// the view model's cells do.
final class CellTransfer {
  /// Creates the move from the cell named [from] to the cell named [to].
  const CellTransfer(this.from, this.to);

  /// The cell left.
  final CellKey from;

  /// The cell reached.
  final CellKey to;
}
