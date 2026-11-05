import 'i_piece_source.dart';
import '../contracts/i_random_source.dart';

/// Hands out a fixed list of pieces, in order, ignoring the random source.
///
/// Strategy pattern: a concrete strategy, for levels with a set sequence.
final class FixedPieceSource<TPiece extends Object>
    implements IPieceSource<TPiece> {
  /// Creates the source from [pieces]; the list is copied.
  FixedPieceSource(List<TPiece> pieces) : _pieces = List.of(pieces);

  final List<TPiece> _pieces;
  int _next = 0;

  /// How many pieces are left.
  int get remaining => _pieces.length - _next;

  /// Returns the next piece; throws [StateError] when none are left.
  @override
  TPiece next(IRandomSource random) {
    if (_next >= _pieces.length) {
      throw StateError('The fixed piece source is exhausted.');
    }
    return _pieces[_next++];
  }
}
