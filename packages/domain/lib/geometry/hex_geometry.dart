import 'hex_axis.dart';
import 'hex_coord.dart';
import 'hex_direction.dart';
import 'i_axis.dart';
import 'i_coord.dart';
import 'i_direction.dart';
import 'i_grid_geometry.dart';

/// The geometry of a hexagonal grid in axial coordinates: six directions,
/// three axes.
final class HexGeometry implements IGridGeometry {
  /// Creates the geometry.
  const HexGeometry();

  @override
  List<IDirection> get directions => HexDirection.values;

  @override
  List<IAxis> get axes => HexAxis.values;

  @override
  ICoord get origin => HexCoord.origin;

  /// The column is q and the row is r.
  @override
  ICoord cellAt(int column, int row) => HexCoord(column, row);

  /// Starts [distance] steps south-west of [center] and turns with the six
  /// directions, [distance] cells along each.
  @override
  List<ICoord> ring(ICoord center, int distance) {
    if (distance < 0) {
      throw ArgumentError.value(distance, 'distance', 'must not be negative');
    }
    if (distance == 0) return [center];
    final ring = <ICoord>[];
    var at = center + HexDirection.southWest.step.scaled(distance);
    for (final direction in HexDirection.values) {
      for (var i = 0; i < distance; i++) {
        ring.add(at);
        at = at + direction.step;
      }
    }
    return ring;
  }
}
