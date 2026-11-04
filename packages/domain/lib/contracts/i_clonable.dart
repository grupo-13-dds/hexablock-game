/// A type that can produce an independent copy of itself.
///
/// Prototype pattern: the prototype. Boards, stacks and game states are
/// mutable, so whoever keeps a copy (undo, previews, iterators) clones first
/// and never shares the original.
abstract interface class IClonable<T> {
  /// Returns a copy that shares no mutable data with this object.
  T clone();
}
