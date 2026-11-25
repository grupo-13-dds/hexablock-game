import 'dart:math';

/// One cell to draw: its index and the polygon around it.
///
/// Every game's view model draws its board and its pieces with these, so a
/// widget only paints polygons and never knows the grid's shape. Immutable.
final class CellView {
  /// Creates the view of the cell at [index], outlined by [corners]
  /// (copied).
  CellView(this.index, List<Point<double>> corners)
    : corners = List.unmodifiable(corners);

  /// The cell's place in the list that holds it: the board's cells or a
  /// piece's footprint. A screen names a board cell by it, and the game's
  /// input mapper finds the cell again from it.
  final int index;

  /// The corners around the cell, in layout units.
  final List<Point<double>> corners;

  /// The middle of the cell: the average of its corners, where a screen
  /// writes what the cell holds.
  Point<double> get center {
    var x = 0.0;
    var y = 0.0;
    for (final corner in corners) {
      x += corner.x;
      y += corner.y;
    }
    return Point(x / corners.length, y / corners.length);
  }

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
