import '../../shared/i_scoring_policy.dart';
import 'merge_state.dart';

/// Scores a move as the sum of the values the merges produced, read from
/// the state's `lastTurn` (MRG-07).
///
/// Strategy pattern: a concrete scoring policy.
final class MergeScoring implements IScoringPolicy<MergeState> {
  /// Creates the policy.
  const MergeScoring();

  @override
  int pointsFor(MergeState before, MergeState after) {
    var points = 0;
    for (final tile in after.lastTurn.merged) {
      points += tile.value;
    }
    return points;
  }
}
