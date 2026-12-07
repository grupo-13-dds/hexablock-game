import 'merge_tile.dart';

/// What one Hexa Merge turn did, as its scoring and its rules read it: the
/// tiles its merges produced, and whether it made the match's first target
/// tile.
///
/// The rules write it into the state every turn (`MergeState.lastTurn`); the
/// scoring policy reads [merged], so it reads typed tiles instead of telling
/// events apart by type, and the rules read [madeTarget] to win (MRG-08).
/// Immutable.
final class MergeTurn {
  /// Creates the record of a turn that produced [merged], one tile per merge,
  /// and that made the match's first target tile when [madeTarget]; a new
  /// game starts with no merge.
  const MergeTurn([this.merged = const [], this.madeTarget = false]);

  /// The tiles the turn's merges produced, one per merge.
  final List<MergeTile> merged;

  /// Whether the turn made the match's first target tile, which wins
  /// (MRG-08).
  final bool madeTarget;
}
