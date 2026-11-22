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
/// `Comparable` comes from `dart:core`, the library every Dart file imports;
/// it is not a package dependency, and Dart's own `sort()` and sorted
/// collections only work with it.
///
/// Every coordinate of a match comes from the same grid, because one
/// `IGridGeometry`, given to the variant's factory, makes them all. Adding,
/// subtracting or comparing coordinates of two different grids is a
/// programming error. An implementation catches it only when the number of
/// components differs from its own, and throws [ArgumentError]; a coordinate
/// of another grid with the same number of components is not detected.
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
