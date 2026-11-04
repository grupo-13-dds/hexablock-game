import '../../geometry/hex_coord.dart';

/// The only move of Hexa Merge: slide every tile toward one of the six
/// directions.
///
/// Command pattern: the request the engine wraps in a `MoveCommand`. The rules
/// reject a [direction] that is not one of `HexCoord.directions`.
final class SlideMove {
  /// Creates a slide toward [direction].
  const SlideMove(this.direction);

  /// The unit step the tiles slide along.
  final HexCoord direction;

  @override
  bool operator ==(Object other) =>
      other is SlideMove && other.direction == direction;

  @override
  int get hashCode => direction.hashCode;

  @override
  String toString() => 'SlideMove(${direction.q}, ${direction.r})';
}
