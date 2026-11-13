import 'i_piece_source.dart';
import '../contracts/i_random_source.dart';

/// Draws pieces at random, each with its own weight.
///
/// Strategy pattern: a concrete strategy. It remembers nothing between
/// draws: what comes next is decided by the generator it is handed.
final class WeightedPieceSource<TPiece extends Object>
    implements IPieceSource<TPiece> {
  /// Creates the source from the weight of each piece. The map is copied,
  /// and its order is the order the draw walks the pieces in. Each piece is
  /// one key: pieces that are equal share one entry, with one weight.
  ///
  /// Throws [ArgumentError] when [weights] is empty or a weight is not
  /// positive.
  WeightedPieceSource(Map<TPiece, int> weights)
    : this._(Map.unmodifiable(weights));

  /// Reads the total from the copy itself, so the total and the draw always
  /// walk the same entries, whatever equality the caller's map used.
  WeightedPieceSource._(Map<TPiece, int> weights)
    : _weights = weights,
      _total = weights.values.fold(0, (sum, weight) => sum + weight) {
    if (weights.isEmpty) {
      throw ArgumentError.value(weights, 'weights', 'must not be empty');
    }
    if (weights.values.any((weight) => weight <= 0)) {
      throw ArgumentError.value(weights, 'weights', 'weights must be positive');
    }
  }

  /// Each piece and its weight, in drawing order.
  final Map<TPiece, int> _weights;
  final int _total;

  /// Never: a weighted draw always has a piece to give.
  @override
  bool get isExhausted => false;

  @override
  TPiece next(IRandomSource random) {
    var pick = random.nextInt(_total);
    for (final entry in _weights.entries) {
      if (pick < entry.value) return entry.key;
      pick -= entry.value;
    }
    return _weights.keys.last;
  }

  /// Returns a new source with the same pieces and weights.
  @override
  WeightedPieceSource<TPiece> clone() =>
      WeightedPieceSource<TPiece>._(_weights);
}
