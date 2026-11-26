import 'dart:math';

/// One direction of the grid, with the way it points on screen.
///
/// A screen that reads a swipe compares it with these vectors to find the
/// direction the player meant, so it never needs the grid's math. Like
/// `CellView`, it works for any grid: the vector comes from the board
/// layout. Immutable.
final class DirectionView {
  /// Creates the view of the direction at [index], which points along
  /// [vector] on screen.
  const DirectionView(this.index, this.vector);

  /// The direction's place in the grid's list of directions; a screen names
  /// the direction of a swipe by it, and the game's input mapper finds the
  /// direction again from it.
  final int index;

  /// Where one step in the direction goes on screen, in layout units.
  final Point<double> vector;
}
