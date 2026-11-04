/// The capability of reporting the seed a random sequence started from.
///
/// Interface Segregation: a replay or a test only needs the seed, not the
/// generator.
abstract interface class IRandomSeeded {
  /// The seed the sequence started from.
  int get seed;
}
