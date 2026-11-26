import 'i_clonable.dart';

/// A source of random numbers, so the domain never calls the system generator.
///
/// Strategy pattern: the strategy, not a port like `IClock`. Its
/// implementations are pure, deterministic domain code (`SeededRandom`,
/// `NoRandom`); what comes from outside the domain is only the seed, which
/// the outer layers choose. Every source starts from a seed, so the same
/// seed gives the same game (§1.4, LIN-11, MRG-11). Tests replace it with a
/// stub that has a fixed seed (TST-03), either a real generator or a
/// scripted sequence.
///
/// Prototype pattern: a source is a value a game state holds and copies with
/// itself. A copy continues from the same point without moving the original,
/// so a snapshot of the state is also a snapshot of what comes next, and undo
/// or redo give the same draws again (MRG-10). [at] makes the source a
/// saved match left off with, from its [seed] and [step] alone, so a saved
/// match deals the same pieces after it is reopened (S3 of the saved
/// matches); the caller asks a source of the right kind for it, and never
/// names a concrete generator.
abstract interface class IRandomSource implements IClonable<IRandomSource> {
  /// The seed the sequence started from.
  int get seed;

  /// How many numbers were drawn since [seed]; a copy keeps it.
  int get step;

  /// A source of this kind that starts at [seed] with [step] numbers already
  /// drawn, so its next number is the one this kind of source draws after
  /// [step] draws from [seed].
  ///
  /// Throws [ArgumentError] when [step] is negative.
  IRandomSource at({required int seed, required int step});

  /// A number from 0 up to, but not including, [max], which must be positive.
  int nextInt(int max);
}
