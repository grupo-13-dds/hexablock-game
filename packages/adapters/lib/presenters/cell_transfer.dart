/// What sits on one board cell moving to another, by index.
///
/// A value object of the presentation: [from] and [to] are indexes in the
/// view model's cells.
final class CellTransfer {
  /// Creates the move from the cell at [from] to the cell at [to].
  const CellTransfer(this.from, this.to);

  /// The index of the cell left.
  final int from;

  /// The index of the cell reached.
  final int to;
}
