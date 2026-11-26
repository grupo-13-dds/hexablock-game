import '../cell_view.dart';
import '../phase_view.dart';
import '../piece_view.dart';

/// What the Lines screen draws: the board, the filled cells, the tray, the
/// score and the match's phase.
///
/// Immutable data, ready to draw: the cells are polygons named by index and
/// the fills are palette indexes, so the screen needs no grid math and no
/// domain type.
final class LinesViewModel {
  /// Creates the view model; the collections are copied.
  LinesViewModel({
    required List<CellView> cells,
    required Map<int, int> fills,
    required List<PieceView> tray,
    required Set<int> usedSlots,
    required this.score,
    required this.phase,
  }) : cells = List.unmodifiable(cells),
       fills = Map.unmodifiable(fills),
       tray = List.unmodifiable(tray),
       usedSlots = Set.unmodifiable(usedSlots);

  /// Every cell of the board, filled or not; each cell's index is its place
  /// in this list.
  final List<CellView> cells;

  /// The color of each filled cell, by cell index: the index of the color
  /// in the game's palette.
  final Map<int, int> fills;

  /// The tray's pieces, by slot; a used slot's piece is still listed.
  final List<PieceView> tray;

  /// The slots already played since the tray was last refilled (LIN-02).
  final Set<int> usedSlots;

  /// The score so far.
  final int score;

  /// Where the match is: playing, paused or over.
  final PhaseView phase;
}
