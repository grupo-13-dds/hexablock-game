/// An iterator over positions of a board, created by the board itself.
///
/// Iterator pattern: the iterator, the GoF one written by hand. It uses no
/// language iterator protocol (no `dart:core` `Iterator` or `Iterable`, no
/// `for-in`, no generators); callers walk it with
/// `while (it.hasNext()) { final x = it.next(); }`. It walks positions worked
/// out from the outline when it is created, never the board's cells, so
/// changing the board while iterating is safe.
abstract interface class IBoardIterator<T> {
  /// Whether [next] has an element left to return.
  bool hasNext();

  /// Returns the next element and advances past it.
  ///
  /// Throws [StateError] when nothing is left, that is when [hasNext] is
  /// false.
  T next();
}
