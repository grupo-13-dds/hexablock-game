import '../capabilities/i_rotatable.dart';

/// One cell address on a grid, whatever the grid's shape.
///
/// Value Object: immutable and compared by value, so it can be a map key.
/// The board, the shapes, the iterators, the pieces and the moves hold
/// coordinates through this interface; only a grid's own classes (for a
/// hexagonal grid, `HexCoord` and `HexGeometry`) know what the numbers mean.
/// It is ordered ([compareTo]) so a walk over a set of cells is always in the
/// same order, and it turns around the origin through `IRotatable`, by the
/// grid's own step (60 degrees on a hexagonal grid).
///
/// Every coordinate of a match comes from the same grid. Adding or comparing
/// coordinates of two different grids is a programming error, and an
/// implementation throws [ArgumentError] when the number of components does
/// not match its own.
abstract interface class ICoord
    implements IRotatable<ICoord>, Comparable<ICoord> {
  /// The numbers of this coordinate, as its grid defines them. Only the
  /// grid's own coordinate class reads them, in one place, to combine two
  /// coordinates.
  List<int> get components;

  /// The coordinate-wise sum.
  ICoord operator +(ICoord other);

  /// The coordinate-wise difference.
  ICoord operator -(ICoord other);
}
