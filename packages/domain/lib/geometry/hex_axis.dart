import 'hex_coord.dart';

/// One line direction across the grid, given by a unit step.
///
/// Value Object. Iterators take a list of axes, so an outline can be walked
/// along more or fewer than the standard three. It is its own type, not a
/// bare [HexCoord], because an axis is a family of parallel lines (a step and
/// its opposite), not a place: typing it keeps a position or an arbitrary
/// offset from being passed where a line direction is expected.
final class HexAxis {
  /// Creates an axis that advances by [step].
  const HexAxis(this.step);

  /// The axis along the columns: step (1, 0).
  static const HexAxis q = HexAxis(HexCoord(1, 0));

  /// The axis along the rows: step (0, 1).
  static const HexAxis r = HexAxis(HexCoord(0, 1));

  /// The axis along the diagonal: step (1, -1).
  ///
  /// The three standard steps are pairwise non-opposite directions, so each
  /// of the six neighbor directions lies on exactly one axis.
  static const HexAxis s = HexAxis(HexCoord(1, -1));

  /// The three axes of a hexagonal grid.
  static const List<HexAxis> standard = [q, r, s];

  /// The unit step along this axis.
  final HexCoord step;

  @override
  bool operator ==(Object other) => other is HexAxis && other.step == step;

  @override
  int get hashCode => step.hashCode;

  @override
  String toString() => 'HexAxis($step)';
}
