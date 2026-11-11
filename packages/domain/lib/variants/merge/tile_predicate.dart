/// A test on one tile, such as "is this the winning tile?".
///
/// Hexa Merge's rules take their win condition as a predicate, so they never
/// compare two tiles with `==`: they rely only on what the `IMergeable` bound
/// promises, and a tile type needs no value equality to be played.
typedef TilePredicate<T> = bool Function(T tile);
