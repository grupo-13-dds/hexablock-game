/// A source of random numbers, so the domain never calls the system generator.
///
/// A port: every source starts from a seed, so the same seed gives the same
/// game (§1.4, LIN-11, MRG-11). Tests replace it with a stub that has a fixed
/// seed (TST-03), either a real generator or a scripted sequence.
abstract interface class IRandomSource {
  /// The seed the sequence started from.
  int get seed;

  /// A number from 0 up to, but not including, [max], which must be positive.
  int nextInt(int max);
}
