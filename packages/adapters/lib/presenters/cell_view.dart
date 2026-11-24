import 'dart:math';

import 'package:domain/geometry/i_coord.dart';

/// One cell to draw: its coordinate and the polygon around it.
///
/// Every game's view model draws its board and its pieces with these, so a
/// widget only paints polygons and never knows the grid's shape. Immutable.
final class CellView {
  /// Creates the view of [coord], outlined by [corners] (copied).
  CellView(this.coord, List<Point<double>> corners)
    : corners = List.unmodifiable(corners);

  /// The cell, as the domain names it; a move built from a drop uses it.
  final ICoord coord;

  /// The corners around the cell, in layout units.
  final List<Point<double>> corners;

  /// Whether [point] lies inside the cell, so a screen can find the cell
  /// under a finger with any grid shape.
  // Ray casting (even-odd rule): a point is inside a polygon when a ray from
  // it crosses the polygon's edges an odd number of times. Source: W. Randolph
  // Franklin, "PNPOLY - Point Inclusion in Polygon Test"
  // (https://wrfranklin.org/Research/Short_Notes/pnpoly.html). Suggested by
  // Claude (Opus 5.5); reviewed and tested by the team.
  bool contains(Point<double> point) {
    var inside = false;
    for (var i = 0, j = corners.length - 1; i < corners.length; j = i++) {
      final a = corners[i];
      final b = corners[j];
      final crosses =
          (a.y > point.y) != (b.y > point.y) &&
          point.x < (b.x - a.x) * (point.y - a.y) / (b.y - a.y) + a.x;
      if (crosses) inside = !inside;
    }
    return inside;
  }
}
