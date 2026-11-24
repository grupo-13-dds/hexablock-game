import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/variants/fit/piece_id.dart';

import '../cell_view.dart';
import '../piece_view.dart';

/// What the Fit screen draws: the figure, the pieces already placed, the
/// tray with every turn of each piece, the moves and the time that decide
/// the stars, the stars and the match's phase.
///
/// Immutable data, ready to draw: the cells are polygons and each tray
/// piece comes already turned, so the screen needs no grid math to rotate a
/// piece (FIT-06).
final class FitViewModel {
  /// Creates the view model; the collections are copied.
  FitViewModel({
    required List<CellView> cells,
    required Map<ICoord, PieceId> fills,
    required List<List<PieceView<PieceId>>> tray,
    required Set<int> usedSlots,
    required this.moves,
    required this.elapsed,
    required this.stars,
    required this.phase,
  }) : cells = List.unmodifiable(cells),
       fills = Map.unmodifiable(fills),
       tray = List.unmodifiable([
         for (final turns in tray) List<PieceView<PieceId>>.unmodifiable(turns),
       ]),
       usedSlots = Set.unmodifiable(usedSlots);

  /// Every cell of the figure, filled or not.
  final List<CellView> cells;

  /// The piece that covers each filled cell.
  final Map<ICoord, PieceId> fills;

  /// The tray, by slot: each slot's piece in every turn, the unturned piece
  /// first; turn `n` is the piece rotated `n` steps, the rotation a
  /// placement names. A used slot's piece is still listed.
  final List<List<PieceView<PieceId>>> tray;

  /// The slots already placed and not refilled (FIT-04).
  final Set<int> usedSlots;

  /// The placements made so far; turns, undo and redo do not count
  /// (FIT-10).
  final int moves;

  /// The playing time so far, paused time excluded (FIT-11).
  final Duration elapsed;

  /// The stars, given only when the level is won (FIT-12, FIT-14).
  final int stars;

  /// Where the match is: playing, paused or won (a level cannot be lost,
  /// FIT-08).
  final MatchPhase phase;
}
