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
}
