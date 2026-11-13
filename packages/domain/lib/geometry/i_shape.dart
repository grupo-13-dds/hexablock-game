import '../capabilities/i_rotatable.dart';
import '../contracts/i_clonable.dart';
import 'i_coord.dart';

/// A set of coordinates: a board outline, a level figure or a piece footprint.
///
/// Composite pattern: the component. Leaves and composites answer the same
/// questions, so callers never ask which kind of shape they hold. Prototype
/// pattern: a shape is immutable, so rotating or moving it already returns a
/// new shape; `clone()` gives an equal new one, for owners that copy
/// themselves (pieces, boards). Value Object pattern: two shapes are equal
/// when they cover the same coordinates, however their parts are grouped.
abstract interface class IShape
    implements IRotatable<IShape>, IClonable<IShape> {
  /// Every coordinate of the shape, in the order the shape was built, which
  /// is the same every time.
  Set<ICoord> get cells;

  /// The number of coordinates.
  int get size;

  /// Whether [coord] belongs to the shape.
  bool contains(ICoord coord);

  /// A copy of the shape moved by [offset].
  IShape translated(ICoord offset);
}
