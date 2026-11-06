import '../../geometry/hex_coord.dart';

/// The only move of Hexa Fit: put the tray piece in [slot], turned by
/// [rotation] sixths of a turn, on the board with its footprint's origin on
/// [anchor].
///
/// Rotating is not a move of its own (FIT-06, FIT-10): the player turns the
/// piece before placing it, and the placement carries the turn.
///
/// Command pattern: the request the engine wraps in a command and hands to the
/// rules.
final class FitPlacement {
  /// Creates the move for the tray [slot], the board [anchor] and the
  /// [rotation] in steps of 60 degrees (negative turns the other way).
  const FitPlacement(this.slot, this.anchor, {this.rotation = 0});

  /// Index of the tray slot that holds the piece to place.
  final int slot;

  /// Board coordinate the turned piece's footprint is translated to.
  final HexCoord anchor;

  /// Steps of 60 degrees the piece is turned before it is placed.
  final int rotation;

  @override
  bool operator ==(Object other) =>
      other is FitPlacement &&
      other.slot == slot &&
      other.anchor == anchor &&
      other.rotation == rotation;

  @override
  int get hashCode => Object.hash(slot, anchor, rotation);

  @override
  String toString() => 'FitPlacement($slot, $anchor, rotation: $rotation)';
}
