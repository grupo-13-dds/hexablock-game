import 'hex_coord.dart';
import 'i_hex_shape_component.dart';

/// A shape made of child shapes; its cells are the union of theirs.
///
/// Composite pattern: the composite. Children may be leaves or other
/// composites, so any figure (hexagon, parallelogram, a piece) is one type.
final class CompositeShape implements IHexShapeComponent {
  /// Creates a shape from [children]; the list is copied.
  CompositeShape(List<IHexShapeComponent> children)
    : children = List.unmodifiable(children),
      cells = Set.unmodifiable({for (final c in children) ...c.cells});

  /// The components this shape is made of.
  final List<IHexShapeComponent> children;

  @override
  final Set<HexCoord> cells;

  @override
  int get size => cells.length;

  @override
  bool contains(HexCoord coord) => cells.contains(coord);

  @override
  CompositeShape translated(HexCoord offset) =>
      CompositeShape([for (final c in children) c.translated(offset)]);

  @override
  CompositeShape rotated(int steps) =>
      CompositeShape([for (final c in children) c.rotated(steps)]);
}
