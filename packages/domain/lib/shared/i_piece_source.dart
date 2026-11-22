import '../contracts/i_clonable.dart';
import '../contracts/i_random_source.dart';

/// Decides which piece comes next.
///
/// Strategy pattern: the strategy. A variant picks how its pieces are drawn
/// (weighted at random, or a fixed list for a level) without the engine
/// knowing.
///
/// Prototype pattern: a game state holds its source and copies it with
/// itself, so a source that remembers where it is (a fixed list) goes back
/// with the state on undo. A source that only draws has nothing to remember:
/// what comes next is in the generator the state also holds.
abstract interface class IPieceSource<TPiece extends Object>
    implements IClonable<IPieceSource<TPiece>> {
  /// Whether no piece is left to deal. A source that draws at random never
  /// runs out; a fixed list does, and callers check before asking for more.
  bool get isExhausted;

  /// Returns the next piece, using [random] when the source is random.
  ///
  /// Throws [StateError] when the source [isExhausted].
  TPiece next(IRandomSource random);
}
