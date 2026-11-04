import '../capabilities/i_rotatable.dart';
import 'hex_coord.dart';

/// A set of coordinates: a board outline, a level figure or a piece footprint.
///
/// Composite pattern: the component. Leaves and composites answer the same
/// questions, so callers never ask which kind of shape they hold.
abstract interface class IHexShapeComponent
    implements IRotatable<IHexShapeComponent> {
  /// Every coordinate of the shape.
  Set<HexCoord> get cells;

  /// The number of coordinates.
  int get size;

  /// Whether [coord] belongs to the shape.
  bool contains(HexCoord coord);

  /// A copy of the shape moved by [offset].
  IHexShapeComponent translated(HexCoord offset);
}
