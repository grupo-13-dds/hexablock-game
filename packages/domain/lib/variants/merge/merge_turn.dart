import 'merge_tile.dart';

/// What one Hexa Merge turn did, as its scoring reads it: the tiles its
/// merges produced.
///
/// The rules write it into the state every turn (`MergeState.lastTurn`) and
/// the scoring policy reads it, so the policy reads typed tiles instead of
/// telling events apart by type. Immutable.
final class MergeTurn {
  /// Creates the record of a turn that produced [merged], one tile per merge;
  /// a new game starts with no merge.
  const MergeTurn([this.merged = const []]);

  /// The tiles the turn's merges produced, one per merge.
  final List<MergeTile> merged;
}
