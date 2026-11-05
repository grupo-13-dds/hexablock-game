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
    : _draw = WeightedPieceSource<MergeTile>([
        // TENTATIVE (OPEN-12): team to confirm the 9:1 odds of a 2 over a 4.
        (MergeTile(2), 9),
        (MergeTile(4), 1),
      ]);

  final WeightedPieceSource<MergeTile> _draw;

  @override
  MergeTile next(IRandomSource random) => _draw.next(random);
}
