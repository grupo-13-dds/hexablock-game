import 'i_piece_source.dart';
import '../contracts/i_clonable.dart';
import '../contracts/i_random_source.dart';

/// Hands out a fixed list of pieces, in order, ignoring the random source.
///
/// Strategy pattern: a concrete strategy, for levels with a set sequence.
/// Prototype pattern: it remembers which piece comes next, so a game that uses
/// it keeps it inside its state and clones it with the state. Undo then
/// restores the position along with the board. A weighted source needs no
/// such care, because its position lives in the engine's random generator,
/// which the engine's snapshots copy.
///
/// `TPiece extends IClonable<TPiece>`: each piece is dealt as a copy, so a
/// piece the game changes (a stack of chips, for example) never changes the
/// list, and a replay after undo deals the original again.
final class FixedPieceSource<TPiece extends IClonable<TPiece>>
    implements IPieceSource<TPiece>, IClonable<FixedPieceSource<TPiece>> {
  /// Creates the source from copies of [pieces], so the caller can keep and
  /// change its own pieces without changing what the source deals.
  FixedPieceSource(List<TPiece> pieces)
    : this._([for (final piece in pieces) piece.clone()], 0);

  FixedPieceSource._(this._pieces, this._next);

  final List<TPiece> _pieces;
  int _next;

  /// Whether no piece is left to deal (FIT-04, FIT-07).
  bool get isExhausted => _next >= _pieces.length;

  /// Returns a copy of the next piece; throws [StateError] when the source
  /// [isExhausted], so callers check it first.
  ///
  /// A fixed list draws nothing, so [random] is ignored. The parameter stays
  /// so that every source shares one `IPieceSource` interface and the engine
  /// hands its one generator to whichever source a variant uses; the cost is a
  /// parameter this source never reads.
  @override
  TPiece next(IRandomSource random) {
    if (isExhausted) {
      throw StateError('The fixed piece source is exhausted.');
    }
    return _pieces[_next++].clone();
  }

  /// Returns a new source with copies of the pieces, at the same position.
  @override
  FixedPieceSource<TPiece> clone() => FixedPieceSource<TPiece>._([
    for (final piece in _pieces) piece.clone(),
  ], _next);
}
