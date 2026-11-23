import '../../geometry/i_direction.dart';

/// The only move of Hexa Merge: slide every tile toward one of the
/// directions of the board's grid.
///
/// Command pattern: the request the session wraps in a `MoveCommand`. A
/// [direction] is one of the grid's own directions, so a slide toward
/// anything else cannot be written (MRG-03).
final class SlideMove {
  /// Creates a slide toward [direction].
  const SlideMove(this.direction);

  /// The direction the tiles slide in.
  final IDirection direction;

  @override
  bool operator ==(Object other) =>
      other is SlideMove && other.direction == direction;

  @override
  int get hashCode => direction.hashCode;

  @override
  String toString() => 'SlideMove($direction)';
}
