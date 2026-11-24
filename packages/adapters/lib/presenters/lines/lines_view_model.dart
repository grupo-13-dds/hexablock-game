import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/variants/lines/color.dart';

import '../cell_view.dart';
import '../piece_view.dart';

/// What the Lines screen draws: the board, the filled cells, the tray, the
/// score and the match's phase.
///
/// Immutable data, ready to draw: the cells are polygons, so the screen
/// needs no grid math.
final class LinesViewModel {
  /// Creates the view model; the collections are copied.
  LinesViewModel({
    required List<CellView> cells,
    required Map<ICoord, Color> fills,
    required List<PieceView<Color>> tray,
    required Set<int> usedSlots,
    required this.score,
    required this.phase,
  }) : cells = List.unmodifiable(cells),
       fills = Map.unmodifiable(fills),
       tray = List.unmodifiable(tray),
       usedSlots = Set.unmodifiable(usedSlots);

  /// Every cell of the board, filled or not.
  final List<CellView> cells;

  /// The color of each filled cell.
  final Map<ICoord, Color> fills;

  /// The tray's pieces, by slot; a used slot's piece is still listed.
  final List<PieceView<Color>> tray;

  /// The slots already played since the tray was last refilled (LIN-02).
  final Set<int> usedSlots;

  /// The score so far.
  final int score;

  /// Where the match is: playing, paused or over.
  final MatchPhase phase;
}
