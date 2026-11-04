/// An iterator over the cells of a board, created by the board itself.
///
/// Iterator pattern: the iterator. It extends Dart core [Iterator], so it works
/// with `while (it.moveNext())`. It walks a copy of the board cells and its
/// outline, never the board, so changing the board while iterating is safe.
abstract interface class IHexIterator<T> implements Iterator<T> {}
