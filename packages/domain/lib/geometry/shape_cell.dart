import 'i_coord.dart';
import 'i_shape.dart';

/// A shape of exactly one coordinate.
///
/// Composite pattern: the leaf.
final class ShapeCell implements IShape {
  /// Creates the shape made of the coordinate [at].
  const ShapeCell(this.at);

  /// The coordinate of this cell.
  final ICoord at;

  @override
  Set<ICoord> get cells => {at};

  @override
  int get size => 1;

  @override
  bool contains(ICoord coord) => coord == at;

  @override
  ShapeCell translated(ICoord offset) => ShapeCell(at + offset);

  @override
  ShapeCell rotated(int steps) => ShapeCell(at.rotated(steps));

  /// Returns a new cell on the same coordinate, which is immutable.
  @override
  ShapeCell clone() => ShapeCell(at);

  /// Equal to any shape that covers exactly [at].
  @override
  bool operator ==(Object other) =>
      other is IShape && other.size == 1 && other.contains(at);

  @override
  int get hashCode => Object.hashAllUnordered(cells);
}
