import 'dart:math';

import 'package:domain/geometry/i_direction.dart';

/// One direction of the grid, with the way it points on screen.
///
/// A screen that reads a swipe compares it with these vectors to find the
/// direction the player meant, so it never needs the grid's math. Like
/// `CellView`, it works for any grid: the vector comes from the board
/// layout. Immutable.
final class DirectionView {
  /// Creates the view of [direction], which points along [vector] on
  /// screen.
  const DirectionView(this.direction, this.vector);

  /// The direction, as the domain names it; a move built from a swipe uses
  /// it.
  final IDirection direction;

  /// Where one step in [direction] goes on screen, in layout units.
  final Point<double> vector;
}
