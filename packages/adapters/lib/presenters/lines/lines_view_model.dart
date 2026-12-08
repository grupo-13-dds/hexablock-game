import '../cell_key.dart';
import '../cell_view.dart';
import '../phase_view.dart';
import '../piece_view.dart';

/// What the Lines screen draws: the board, the filled cells, the tray, the
/// score, the streak, the playing time and the match's phase.
///
/// Immutable data, ready to draw: the cells are polygons named by key and
/// the fills are palette indexes, so the screen needs no grid math and no
/// domain type.
final class LinesViewModel {
  /// Creates the view model; the collections are copied.
  LinesViewModel({
    required List<CellView> cells,
    required Map<CellKey, int> fills,
    required List<PieceView> tray,
    required Set<int> usedSlots,
    required this.score,
    required this.streak,
    required this.elapsed,
    required this.phase,
  }) : cells = List.unmodifiable(cells),
       fills = Map.unmodifiable(fills),
       tray = List.unmodifiable(tray),
       usedSlots = Set.unmodifiable(usedSlots);

  /// Every cell of the board, filled or not.
  final List<CellView> cells;

  /// The color of each filled cell, by cell key: the index of the color
  /// in the game's palette.
  final Map<CellKey, int> fills;

  /// The tray's pieces, by slot; a used slot's piece is still listed.
  final List<PieceView> tray;

  /// The slots already played since the tray was last refilled (LIN-02).
  final Set<int> usedSlots;

  /// The score so far.
  final int score;

  /// How many turns in a row have cleared at least one line; 0 after a
  /// turn that cleared nothing (LIN-08).
  final int streak;

  /// The playing time so far, paused time excluded.
  final Duration elapsed;

  /// Where the match is: playing, paused or over.
  final PhaseView phase;
}
