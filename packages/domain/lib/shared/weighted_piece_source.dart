import 'i_piece_source.dart';
import '../contracts/i_random_source.dart';

/// Draws pieces at random, each with its own weight.
///
/// Strategy pattern: a concrete strategy.
final class WeightedPieceSource<TPiece extends Object>
    implements IPieceSource<TPiece> {
  /// Creates the source from `(piece, weight)` pairs; the list is copied.
  ///
  /// Throws [ArgumentError] when [weighted] is empty or a weight is not
  /// positive.
  WeightedPieceSource(List<(TPiece, int)> weighted)
    : _weighted = List.unmodifiable(weighted),
      _total = weighted.fold(0, (sum, entry) => sum + entry.$2) {
    if (weighted.isEmpty) {
      throw ArgumentError.value(weighted, 'weighted', 'must not be empty');
    }
    if (weighted.any((entry) => entry.$2 <= 0)) {
      throw ArgumentError.value(
        weighted,
        'weighted',
        'weights must be positive',
      );
    }
  }

  final List<(TPiece, int)> _weighted;
  final int _total;

  @override
  TPiece next(IRandomSource random) {
    var pick = random.nextInt(_total);
    for (final (piece, weight) in _weighted) {
      if (pick < weight) return piece;
      pick -= weight;
    }
    return _weighted.last.$1;
  }
}
