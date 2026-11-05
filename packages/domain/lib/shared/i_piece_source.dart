import '../contracts/i_random_source.dart';

/// Decides which piece comes next.
///
/// Strategy pattern: the strategy. A variant picks how its pieces are drawn
/// (weighted at random, or a fixed list for a level) without the engine
/// knowing.
abstract interface class IPieceSource<TPiece extends Object> {
  /// Returns the next piece, using [random] when the source is random.
  TPiece next(IRandomSource random);
}
