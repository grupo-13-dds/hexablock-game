/// A type that can produce an independent copy of itself.
///
/// Prototype pattern: the prototype. Boards, stacks and game states are
/// mutable, so whoever keeps a copy (undo, previews, iterators) clones first
/// and never shares the original.
///
/// `clone()` always returns a new object, even when the type is immutable, and
/// copies every part that is itself clonable. The one exception is a Dart enum
/// (such as `Color`): the language allows exactly one instance per value, so
/// its `clone()` can only return that value.
abstract interface class IClonable<T> {
  /// Returns a new object, equal to this one, that shares no clonable part
  /// with it.
  T clone();
}
