import 'hex_coord.dart';
import 'i_hex_shape_component.dart';

/// A shape of exactly one coordinate.
///
/// Composite pattern: the leaf.
final class HexCell implements IHexShapeComponent {
  /// Creates the shape made of the coordinate [at].
  const HexCell(this.at);

  /// The coordinate of this cell.
  final HexCoord at;

  @override
  Set<HexCoord> get cells => {at};

  @override
  int get size => 1;

  @override
  bool contains(HexCoord coord) => coord == at;

  @override
  HexCell translated(HexCoord offset) => HexCell(at + offset);

  @override
  HexCell rotated(int steps) => HexCell(at.rotated(steps));
}
