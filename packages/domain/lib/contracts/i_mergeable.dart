/// A value that can be combined with another one of its own kind, such as two
/// Merge tiles of the same number.
///
/// A bounded generic: rules that merge things ask for `T extends IMergeable<T>`
/// only where they really merge.
abstract interface class IMergeable<T> {
  /// Whether [other] can be merged into this value.
  bool canMergeWith(T other);

  /// Returns the result of merging this value with [other].
  ///
  /// Callers check [canMergeWith] first.
  T mergeWith(T other);
}
