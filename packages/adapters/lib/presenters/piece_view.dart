import 'cell_view.dart';

/// One piece to draw: the cells of its footprint and what fills them.
///
/// Shared by every game that places pieces: [TFill] is the game's own fill,
/// a Lines color or a Fit piece id, which the screen turns into a color.
/// The cells are the footprint around its origin, so a screen that drops
/// the piece knows which footprint cell was grabbed. Immutable.
final class PieceView<TFill> {
  /// Creates the view of a piece made of [cells] (copied) filled with
  /// [fill].
  PieceView(List<CellView> cells, this.fill) : cells = List.unmodifiable(cells);

  /// The footprint's cells, around the piece's origin.
  final List<CellView> cells;

  /// What fills every cell of the piece.
  final TFill fill;
}
