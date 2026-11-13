import 'package:domain/geometry/i_axis.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/geometry/i_direction.dart';
import 'package:domain/geometry/i_grid_geometry.dart';

/// A coordinate on a square grid: a column [x] and a row [y].
///
/// A test double that stands for a second kind of grid, to prove the board,
/// the shapes, the iterators and the variants do not depend on the hexagonal
/// one. It turns 90 degrees per rotation step.
final class FakeSquareCoord implements ICoord {
  /// Creates the coordinate at column [x] and row [y].
  const FakeSquareCoord(this.x, this.y);

  /// The column.
  final int x;

  /// The row.
  final int y;

  @override
  List<int> get components => [x, y];

  @override
  FakeSquareCoord operator +(ICoord other) {
    final square = _squareOf(other);
    return FakeSquareCoord(x + square.x, y + square.y);
  }

  @override
  FakeSquareCoord operator -(ICoord other) {
    final square = _squareOf(other);
    return FakeSquareCoord(x - square.x, y - square.y);
  }

  /// Orders by row, then by column.
  @override
  int compareTo(ICoord other) {
    final square = _squareOf(other);
    return y != square.y ? y.compareTo(square.y) : x.compareTo(square.x);
  }

  /// Turned around the origin by [steps] times 90 degrees: one step sends
  /// east to north. Four steps, in either direction, are the identity.
  @override
  FakeSquareCoord rotated(int steps) {
    var result = this;
    final count = ((steps % 4) + 4) % 4;
    for (var i = 0; i < count; i++) {
      result = FakeSquareCoord(-result.y, result.x);
    }
    return result;
  }

  @override
  bool operator ==(Object other) =>
      other is FakeSquareCoord && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'FakeSquareCoord($x, $y)';
}

FakeSquareCoord _squareOf(ICoord other) {
  final parts = other.components;
  if (parts.length != 2) {
    throw ArgumentError.value(
      other,
      'other',
      'is not a coordinate of a square grid',
    );
  }
  return FakeSquareCoord(parts[0], parts[1]);
}

/// One of the two line directions of a square grid.
enum FakeSquareAxis implements IAxis {
  /// Along the columns: step (1, 0).
  horizontal(FakeSquareCoord(1, 0)),

  /// Along the rows: step (0, 1).
  vertical(FakeSquareCoord(0, 1));

  const FakeSquareAxis(this.step);

  @override
  final FakeSquareCoord step;
}

/// One of the four directions of a square grid, in rotation order.
///
/// North is the step (0, 1). `FixedBoardBuilder` gives a later text row a
/// larger y, so in a text layout north points down the page and south up
/// it.
enum FakeSquareDirection implements IDirection {
  /// Step (1, 0), along the horizontal axis.
  east(FakeSquareCoord(1, 0), FakeSquareAxis.horizontal),

  /// Step (0, 1), along the vertical axis.
  north(FakeSquareCoord(0, 1), FakeSquareAxis.vertical),

  /// Step (-1, 0), against the horizontal axis.
  west(FakeSquareCoord(-1, 0), FakeSquareAxis.horizontal),

  /// Step (0, -1), against the vertical axis.
  south(FakeSquareCoord(0, -1), FakeSquareAxis.vertical);

  const FakeSquareDirection(this.step, this.axis);

  @override
  final FakeSquareCoord step;

  @override
  final FakeSquareAxis axis;

  @override
  bool get alongStep => step == axis.step;
}

/// The geometry of a square grid: four directions, two axes.
final class FakeSquareGeometry implements IGridGeometry {
  /// Creates the geometry.
  const FakeSquareGeometry();

  @override
  List<IDirection> get directions => FakeSquareDirection.values;

  @override
  List<IAxis> get axes => FakeSquareAxis.values;

  @override
  ICoord get origin => const FakeSquareCoord(0, 0);

  /// The column is x and the row is y.
  @override
  ICoord cellAt(int column, int row) => FakeSquareCoord(column, row);

  /// The outline of the square at [distance] cells from [center] (Chebyshev
  /// distance), from its south-west corner, walking [distance] cells along
  /// each of the four directions.
  @override
  List<ICoord> ring(ICoord center, int distance) {
    if (distance < 0) {
      throw ArgumentError.value(distance, 'distance', 'must not be negative');
    }
    if (distance == 0) return [center];
    final ring = <ICoord>[];
    var at = center + FakeSquareCoord(-distance, -distance);
    for (final direction in FakeSquareDirection.values) {
      for (var i = 0; i < distance * 2; i++) {
        ring.add(at);
        at = at + direction.step;
      }
    }
    return ring;
  }
}
