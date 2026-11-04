/// The capability of being turned in steps of 60 degrees.
///
/// Interface Segregation: shapes and pieces rotate; boards and states do not
/// have to.
abstract interface class IRotatable<T> {
  /// Returns this object turned by [steps] sixths of a full turn.
  ///
  /// Negative steps turn the other way; six steps give back the same object.
  T rotated(int steps);
}
