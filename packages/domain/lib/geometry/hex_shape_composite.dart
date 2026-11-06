import 'hex_coord.dart';
import 'i_hex_shape.dart';

/// A shape made of child shapes; its cells are the union of theirs.
///
/// Composite pattern: the composite. Children may be leaves or other
/// composites, so any figure (hexagon, parallelogram, a piece) is one type.
final class HexShapeComposite implements IHexShape {
  /// Creates a shape from [children]; the list is copied.
  HexShapeComposite(List<IHexShape> children)
    : children = List.unmodifiable(children),
      cells = Set.unmodifiable({for (final c in children) ...c.cells});

  /// The components this shape is made of.
  final List<IHexShape> children;

  @override
  final Set<HexCoord> cells;

  @override
  int get size => cells.length;

  @override
  bool contains(HexCoord coord) => cells.contains(coord);

  @override
  HexShapeComposite translated(HexCoord offset) =>
      HexShapeComposite([for (final c in children) c.translated(offset)]);

  @override
  HexShapeComposite rotated(int steps) =>
      HexShapeComposite([for (final c in children) c.rotated(steps)]);

  /// Returns a new composite whose children are clones of these ones.
  @override
  HexShapeComposite clone() =>
      HexShapeComposite([for (final c in children) c.clone()]);

  /// Equal to any shape that covers the same coordinates.
  @override
  bool operator ==(Object other) =>
      other is IHexShape && other.size == size && cells.every(other.contains);

  @override
  int get hashCode => Object.hashAllUnordered(cells);
}
