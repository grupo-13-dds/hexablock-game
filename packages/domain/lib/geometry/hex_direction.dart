import 'hex_axis.dart';
import 'hex_coord.dart';
import 'i_direction.dart';

/// One of the six directions of a hexagonal grid.
///
/// Value Object. It is an enum because a hexagonal grid has exactly these six
/// directions, two per axis, so no other step can be passed as a direction.
/// They are in rotation order: one rotation step sends each direction to the
/// next one (east to north-east, with rows drawn going down the screen).
enum HexDirection implements IDirection {
  /// Step (1, 0), along the q axis.
  east(HexCoord(1, 0), HexAxis.q),

  /// Step (1, -1), along the s axis.
  northEast(HexCoord(1, -1), HexAxis.s),

  /// Step (0, -1), against the r axis.
  northWest(HexCoord(0, -1), HexAxis.r),

  /// Step (-1, 0), against the q axis.
  west(HexCoord(-1, 0), HexAxis.q),

  /// Step (-1, 1), against the s axis.
  southWest(HexCoord(-1, 1), HexAxis.s),

  /// Step (0, 1), along the r axis.
  southEast(HexCoord(0, 1), HexAxis.r);

  const HexDirection(this.step, this.axis);

  @override
  final HexCoord step;

  @override
  final HexAxis axis;

  @override
  bool get alongStep => step == axis.step;
}
