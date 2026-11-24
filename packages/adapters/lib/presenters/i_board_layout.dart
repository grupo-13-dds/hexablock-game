import 'dart:math';

import 'package:domain/geometry/i_coord.dart';

/// Where a grid's cells sit on screen: the outline of each cell as corner
/// points.
///
/// The only presentation class that knows a grid's shape. A hexagonal grid
/// gives six corners per cell, a square grid four, a triangular grid three;
/// everything that draws or hit-tests a board works with the polygons, so
/// another grid needs one new layout and no change to the presenters, the
/// view-model mappers or the widgets. `main` picks the layout that matches
/// the geometry it gives the game's factory. Strategy pattern: the strategy.
abstract interface class IBoardLayout {
  /// The corners of [cell], in order around it, in layout units (the screen
  /// scales them to fit).
  List<Point<double>> cornersOf(ICoord cell);
}
