import '../../contracts/i_random_source.dart';
import '../../shared/i_piece_source.dart';
import 'merge_tile.dart';

/// The tiles that spawn in Hexa Merge: a 2 nine times in ten, a 4 once
/// (MRG-05).
///
/// Strategy pattern: a concrete [IPieceSource]. It owns the spawn odds and
/// draws them itself. It remembers nothing between draws: what comes next
/// is decided by the generator the state hands it.
final class MergeTileSource implements IPieceSource<MergeTile> {
  /// Creates the source. It is not `const`, so [clone] really returns a new
  /// object, as `IClonable` promises.
  MergeTileSource();

  /// The draws a spawn is picked from: ten, one per tenth of a chance.
  static const int _outOf = 10;

  /// The draws, out of [_outOf], that give a 2; the rest give a 4.
  static const int _twos = 9;

  /// Never: a random draw always has a tile to give.
  @override
  bool get isExhausted => false;

  /// A new 2 nine times in ten and a new 4 otherwise, from one draw out of
  /// ten.
  @override
  MergeTile next(IRandomSource random) =>
      random.nextInt(_outOf) < _twos ? MergeTile(2) : MergeTile(4);

  /// Returns a new source; it holds no state.
  @override
  MergeTileSource clone() => MergeTileSource();
}
