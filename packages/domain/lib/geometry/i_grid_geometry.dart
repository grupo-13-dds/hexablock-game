import 'i_axis.dart';
import 'i_coord.dart';
import 'i_direction.dart';

/// What a kind of grid has: its directions, its axes, which cell a column
/// and a row name, and how a ring of cells is walked.
///
/// It is the extension point for another grid shape: a variant on a square
/// grid would bring its own coordinate, axes, directions and geometry, and
/// reuse the board, the shapes and the iterators. Each variant's factory
/// chooses the geometry.
abstract interface class IGridGeometry {
  /// Every direction a cell has a neighbor in, in rotation order.
  List<IDirection> get directions;

  /// Every axis along which lines of cells run.
  List<IAxis> get axes;

  /// The cell every ring is walked around and every piece shape starts
  /// from.
  ICoord get origin;

  /// The cell at [column] and [row]: the two numbers a level file or a
  /// drawing gives for it. On the hex grid they are the axial coordinates
  /// (q, r).
  ICoord cellAt(int column, int row);

  /// The cells at [distance] steps from [center], in walking order; only
  /// [center] when [distance] is 0.
  ///
  /// Throws [ArgumentError] when [distance] is negative.
  List<ICoord> ring(ICoord center, int distance);
}
