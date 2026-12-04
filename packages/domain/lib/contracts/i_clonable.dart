/// A type that can produce an independent copy of itself.
///
/// Prototype pattern: the prototype. Boards, stacks and game states are
/// mutable, so whoever keeps a copy (undo, previews, iterators) clones first
/// and never shares the original.
///
/// `clone()` always returns a new object, even when the type is immutable, and
/// copies every part that is itself clonable. The exceptions are a Dart enum
/// (such as `PieceColor`), because the language allows exactly one instance per
/// value, and a Null Object with no state at all (`NoRandom`): their
/// `clone()` can only return the same value.
abstract interface class IClonable<T> {
  /// Returns a new object, equal to this one, that shares no clonable part
  /// with it.
  T clone();
}
