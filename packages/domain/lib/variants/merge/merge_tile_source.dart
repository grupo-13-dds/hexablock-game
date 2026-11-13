import '../../contracts/i_random_source.dart';
import '../../shared/i_piece_source.dart';
import '../../shared/weighted_piece_source.dart';
import 'merge_tile.dart';

/// The tiles that spawn in Hexa Merge and how likely each one is.
///
/// Strategy pattern: a concrete [IPieceSource]. It owns the spawn weights and
/// delegates the weighted draw to a [WeightedPieceSource] (composition).
final class MergeTileSource implements IPieceSource<MergeTile> {
  /// Creates the source: a 2 is nine times as likely as a 4.
  MergeTileSource()
    : this._(
        WeightedPieceSource<MergeTile>({MergeTile(2): 9, MergeTile(4): 1}),
      );

  MergeTileSource._(this._draw);

  final IPieceSource<MergeTile> _draw;

  @override
  bool get isExhausted => _draw.isExhausted;

  @override
  MergeTile next(IRandomSource random) => _draw.next(random);

  @override
  MergeTileSource clone() => MergeTileSource._(_draw.clone());
}
