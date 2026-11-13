/// The capability of being turned around the origin, in steps of the grid's
/// own rotation.
///
/// Interface Segregation: shapes and pieces rotate; boards and states do not
/// have to.
///
/// A step is the smallest turn that maps the grid onto itself, so how many
/// steps make a full turn is the grid's own: six on a hexagonal grid (60
/// degrees each), four on a square grid (90 degrees each). Code that rotates
/// something never assumes one of them.
abstract interface class IRotatable<T> {
  /// Returns this object turned by [steps] of its grid's rotation.
  ///
  /// Negative steps turn the other way. A full turn of the grid (six steps
  /// on a hexagonal grid, four on a square one), in either direction, gives
  /// back an object equal to this one.
  T rotated(int steps);
}
