import 'package:domain/contracts/i_random_source.dart';
import 'package:domain/shared/i_piece_source.dart';

/// A source that deals the same piece forever and draws nothing from the
/// generator, so a test knows every piece a state will be dealt.
///
/// It stands in for a variant's own random source (`LinesPieceSource`,
/// `MergeTileSource`), whose odds the tests of those classes cover.
final class FakeRepeatingPieceSource<TPiece extends Object>
    implements IPieceSource<TPiece> {
  /// Creates the source that always deals [piece].
  FakeRepeatingPieceSource(this.piece);

  /// The piece every draw gives.
  final TPiece piece;

  /// Never: it always has [piece] to give.
  @override
  bool get isExhausted => false;

  /// Always [piece]; [random] is not read.
  @override
  TPiece next(IRandomSource random) => piece;

  @override
  FakeRepeatingPieceSource<TPiece> clone() =>
      FakeRepeatingPieceSource<TPiece>(piece);
}
