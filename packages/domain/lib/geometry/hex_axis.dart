import 'hex_coord.dart';
import 'i_axis.dart';

/// One of the three line directions of a hexagonal grid, given by a unit
/// step.
///
/// Value Object. It is its own type, not a bare [HexCoord], because an axis
/// is a family of parallel lines (a step and its opposite), not a place:
/// typing it keeps a position or an arbitrary offset from being passed where
/// a line direction is expected. It is an enum because a hexagonal grid has
/// exactly these three axes: no other step can become an axis, so a step and
/// its opposite can never be two different axes. Iterators take a list of
/// axes, so an outline can be walked along one, two or all three. It is the
/// hexagonal grid's [IAxis].
enum HexAxis implements IAxis {
  /// The axis along the columns: step (1, 0).
  q(HexCoord(1, 0)),

  /// The axis along the rows: step (0, 1).
  r(HexCoord(0, 1)),

  /// The axis along the diagonal: step (1, -1).
  ///
  /// The three steps are pairwise non-opposite directions, so each of the six
  /// neighbor directions lies on exactly one axis.
  s(HexCoord(1, -1));

  const HexAxis(this.step);

  /// The unit step along this axis.
  @override
  final HexCoord step;
}
