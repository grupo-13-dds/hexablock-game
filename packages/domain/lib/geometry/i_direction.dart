import 'i_axis.dart';
import 'i_coord.dart';

/// One way to move on a grid: one cell along one axis, one way or the other.
///
/// A direction is its own type, not a bare coordinate, so a position or an
/// arbitrary offset cannot be passed where a direction is expected.
abstract interface class IDirection {
  /// The one-cell move this direction stands for.
  ICoord get step;

  /// The axis this direction moves along.
  IAxis get axis;

  /// Whether this direction points the same way as its axis's step. A line
  /// is walked in the order of that step, so this says which end of a line a
  /// move in this direction heads for: its end when true, its start when
  /// false.
  bool get alongStep;
}
