import '../capabilities/i_random_seeded.dart';
import '../contracts/i_random_source.dart';

/// The match's random generator, with the controls only the engine uses.
///
/// Interface Segregation: the rules and piece sources draw from the same
/// object through the [IRandomSource] it extends and cannot move it. Only
/// the engine holds it as an [IRestorableRandom]: a snapshot keeps its
/// [position] before a move, and undo, redo or a refused move put it back
/// with [moveTo], so the same tiles come again (MRG-10). The saved point is
/// a number, so the engine never needs to know the generator's class.
abstract interface class IRestorableRandom
    implements IRandomSource, IRandomSeeded {
  /// Where the sequence is now. With the seed, it fixes every later draw.
  int get position;

  /// Puts the sequence at [position], one this generator gave, so the next
  /// draws repeat the ones made from there.
  ///
  /// Throws [ArgumentError] when [position] is not one this generator can
  /// be at.
  void moveTo(int position);
}
