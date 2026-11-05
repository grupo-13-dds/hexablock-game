import 'hex_coord.dart';
import 'i_hex_shape.dart';

/// A shape of exactly one coordinate.
///
/// Composite pattern: the leaf.
final class HexShapeCell implements IHexShape {
  /// Creates the shape made of the coordinate [at].
  const HexShapeCell(this.at);

  /// The coordinate of this cell.
  final HexCoord at;

  @override
  Set<HexCoord> get cells => {at};

  @override
  int get size => 1;

  @override
  bool contains(HexCoord coord) => coord == at;

  @override
  HexShapeCell translated(HexCoord offset) => HexShapeCell(at + offset);

  @override
  HexShapeCell rotated(int steps) => HexShapeCell(at.rotated(steps));

  /// Returns a new cell on a new, equal coordinate.
  @override
  HexShapeCell clone() => HexShapeCell(HexCoord(at.q, at.r));

  /// Equal to any shape that covers exactly [at].
  @override
  bool operator ==(Object other) =>
      other is IHexShape && other.size == 1 && other.contains(at);

  @override
  int get hashCode => Object.hashAllUnordered(cells);
}
