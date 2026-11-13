import '../contracts/i_random_source.dart';

/// The generator of a game with no randomness: every draw is 0.
///
/// Null Object pattern: a game that never draws (Hexa Fit, whose pieces come
/// in a fixed order) still receives a generator, so every variant is built and
/// played the same way and nobody asks whether a game is random. It has no
/// position to keep, so a copy is the same object.
final class NoRandom implements IRandomSource {
  /// Creates the absent generator.
  const NoRandom();

  @override
  int get seed => 0;

  /// Always 0, the first of any choice.
  ///
  /// Throws [ArgumentError] when [max] is not positive, as every source does.
  @override
  int nextInt(int max) {
    if (max <= 0) throw ArgumentError.value(max, 'max', 'must be positive');
    return 0;
  }

  @override
  NoRandom clone() => this;
}
