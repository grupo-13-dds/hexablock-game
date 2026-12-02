import 'polygon.dart';

/// One piece to draw: the polygons of its footprint and what fills them.
///
/// Shared by every game that places pieces. The fill is a palette index (a
/// Lines color's index, a Fit piece's number), which the screen turns into
/// a color from its own palette. The cells are the footprint around its
/// origin, so a screen that drops the piece knows which footprint cell was
/// grabbed. A piece's cells have no key: nothing names them, so one can
/// never be sent where a board cell is expected. Immutable.
final class PieceView {
  /// Creates the view of a piece made of [cells] (copied) filled with the
  /// palette index [fill].
  PieceView(List<Polygon> cells, this.fill) : cells = List.unmodifiable(cells);

  /// The footprint's cells, around the piece's origin, in footprint order:
  /// the first is the cell a drop lands.
  final List<Polygon> cells;

  /// The palette index that fills every cell of the piece.
  final int fill;
}
