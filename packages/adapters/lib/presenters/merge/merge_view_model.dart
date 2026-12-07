import 'dart:math';

import '../cell_key.dart';
import '../cell_view.dart';
import '../direction_view.dart';
import '../phase_view.dart';

/// What the Merge screen draws: the board, the number on each tile, the
/// directions a swipe can play, the score, the playing time and the
/// match's phase.
///
/// Immutable data, ready to draw: the cells are polygons and the directions
/// are screen vectors, each named by index, so the screen needs no grid
/// math and no domain type.
final class MergeViewModel {
  /// Creates the view model; the collections are copied.
  ///
  /// Throws [ArgumentError] when [directions] is empty: a swipe must always
  /// have a direction to play.
  MergeViewModel({
    required List<CellView> cells,
    required Map<CellKey, int> tiles,
    required List<DirectionView> directions,
    required this.score,
    required this.elapsed,
    required this.phase,
  }) : cells = List.unmodifiable(cells),
       tiles = Map.unmodifiable(tiles),
       directions = List.unmodifiable(directions) {
    if (directions.isEmpty) {
      throw ArgumentError.value(directions, 'directions', 'must not be empty');
    }
  }

  /// Every cell of the board, holding a tile or not.
  final List<CellView> cells;

  /// The number on each cell that holds a tile, by cell key; the screen
  /// picks the tile's color from it.
  final Map<CellKey, int> tiles;

  /// The board's directions, each with its screen vector (MRG-03); each
  /// direction's index is its place in this list.
  final List<DirectionView> directions;

  /// The score so far.
  final int score;

  /// The playing time so far, paused time excluded.
  final Duration elapsed;

  /// Where the match is: playing, paused, won (the match's first target
  /// tile, MRG-08; the player may keep playing) or lost.
  final PhaseView phase;

  /// The index of the direction that points most nearly along [swipe], a
  /// movement on screen: the one whose vector makes the smallest angle with
  /// it.
  int nearestTo(Point<double> swipe) {
    var best = directions.first;
    var bestCosine = _cosine(best.vector, swipe);
    for (final candidate in directions.skip(1)) {
      final cosine = _cosine(candidate.vector, swipe);
      if (cosine > bestCosine) {
        best = candidate;
        bestCosine = cosine;
      }
    }
    return best.index;
  }

  /// The cosine of the angle between [a] and [b]: 1 when they point the
  /// same way.
  static double _cosine(Point<double> a, Point<double> b) =>
      (a.x * b.x + a.y * b.y) / (a.magnitude * b.magnitude);
}
