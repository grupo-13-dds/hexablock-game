import 'i_coord.dart';
import 'i_shape.dart';

/// A shape made of child shapes; its cells are the union of theirs.
///
/// Composite pattern: the composite. Children may be leaves or other
/// composites, so any figure (hexagon, parallelogram, a piece) is one type.
final class ShapeComposite implements IShape {
  /// Creates a shape from [children]; the list is copied.
  ShapeComposite(List<IShape> children)
    : children = List.unmodifiable(children),
      cells = Set.unmodifiable({for (final c in children) ...c.cells});

  /// The components this shape is made of.
  final List<IShape> children;

  @override
  final Set<ICoord> cells;

  @override
  int get size => cells.length;

  @override
  bool contains(ICoord coord) => cells.contains(coord);

  @override
  ShapeComposite translated(ICoord offset) =>
      ShapeComposite([for (final c in children) c.translated(offset)]);

  @override
  ShapeComposite rotated(int steps) =>
      ShapeComposite([for (final c in children) c.rotated(steps)]);

  /// Returns a new composite whose children are clones of these ones.
  @override
  ShapeComposite clone() =>
      ShapeComposite([for (final c in children) c.clone()]);

  /// Equal to any shape that covers the same coordinates.
  @override
  bool operator ==(Object other) =>
      other is IShape && other.size == size && cells.every(other.contains);

  @override
  int get hashCode => Object.hashAllUnordered(cells);
}
