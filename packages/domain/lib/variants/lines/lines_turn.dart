/// What one Hexa Lines turn did, as its scoring reads it: the cells placed
/// and the lines cleared together.
///
/// The state records it every turn (`LinesState.placed`, `cleared`) and
/// the scoring policy reads it, so the policy reads typed numbers instead of
/// telling events apart by type. Immutable.
final class LinesTurn {
  /// Creates the record of a turn; a new game starts with nothing done.
  const LinesTurn({this.cellsPlaced = 0, this.linesCleared = 0});

  /// The cells the turn's piece covered.
  final int cellsPlaced;

  /// The lines the turn cleared together.
  final int linesCleared;

  /// This turn with [linesCleared] lines cleared, keeping its cells placed.
  LinesTurn withLinesCleared(int linesCleared) =>
      LinesTurn(cellsPlaced: cellsPlaced, linesCleared: linesCleared);
}
