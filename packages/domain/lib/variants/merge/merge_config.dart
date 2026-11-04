import '../../contracts/i_mergeable.dart';
import 'merge_tile.dart';

/// The numbers that tune one Hexa Merge game: board size, target tile, spawn
/// odds and how many tiles the game starts with.
///
/// Generic over the tile so `MergeRules` can read the [target] without knowing
/// the concrete tile. [MergeConfig.standard] holds the assignment's numbers.
final class MergeConfig<TTile extends IMergeable<TTile>> {
  /// Creates a configuration for tiles of type [TTile].
  const MergeConfig({
    required this.target,
    required this.spawnWeights,
    this.radius = 2,
    this.initialTiles = 2, // TENTATIVE (OPEN-12): team to confirm
  });

  /// The configuration of the assignment's game: radius 2, target 2048.
  ///
  /// A null [target] or [spawnWeights] gets the defaults.
  static MergeConfig<MergeTile> standard({
    int radius = 2,
    MergeTile? target,
    // TENTATIVE (OPEN-12): team to confirm the 9:1 odds of a 2 over a 4.
    List<(MergeTile, int)>? spawnWeights,
    // TENTATIVE (OPEN-12): team to confirm the number of starting tiles.
    int initialTiles = 2,
  }) => MergeConfig<MergeTile>(
    target: target ?? MergeTile(2048),
    spawnWeights: spawnWeights ?? [(MergeTile(2), 9), (MergeTile(4), 1)],
    radius: radius,
    initialTiles: initialTiles,
  );

  /// The radius of the hexagonal board (2 gives 19 cells).
  final int radius;

  /// The tile whose appearance wins the match.
  final TTile target;

  /// The tiles that can spawn after a move, each with its weight.
  final List<(TTile, int)> spawnWeights;

  /// How many tiles the board holds before the first move.
  final int initialTiles;
}
