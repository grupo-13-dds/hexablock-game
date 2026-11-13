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
/// or redo give the same draws again (MRG-10).
abstract interface class IRandomSource implements IClonable<IRandomSource> {
  /// The seed the sequence started from.
  int get seed;

  /// A number from 0 up to, but not including, [max], which must be positive.
  int nextInt(int max);
}
