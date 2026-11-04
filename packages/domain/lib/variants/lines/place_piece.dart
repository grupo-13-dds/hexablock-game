import '../../geometry/hex_coord.dart';

/// The only move of Hexa Lines: put the tray piece in [slot] on the board with
/// its footprint's origin on [anchor].
///
/// Command pattern: the request the engine wraps in a command and hands to the
/// rules.
final class PlacePiece {
  /// Creates the move for the tray [slot] and the board [anchor].
  const PlacePiece(this.slot, this.anchor);

  /// Index of the tray slot that holds the piece to place.
  final int slot;

  /// Board coordinate the piece's footprint is translated to.
  final HexCoord anchor;

  @override
  bool operator ==(Object other) =>
      other is PlacePiece && other.slot == slot && other.anchor == anchor;

  @override
  int get hashCode => Object.hash(slot, anchor);

  @override
  String toString() => 'PlacePiece($slot, $anchor)';
}
