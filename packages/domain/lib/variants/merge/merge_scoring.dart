import '../../contracts/i_mergeable.dart';
import '../../engine/events/i_domain_event.dart';
import '../../shared/i_scoring_policy.dart';
import 'merge_state.dart';
import 'tiles_merged.dart';

/// Scores a move as the sum of the values the merges produced.
///
/// Strategy pattern: a concrete scoring policy. The tile type is only bounded
/// by `IMergeable`, which has no number, so the policy receives [valueOf] to
/// read one; it stays generic instead of being tied to a single tile class.
final class MergeScoring<TTile extends IMergeable<TTile>>
    implements IScoringPolicy<MergeState<TTile>> {
  /// Creates a policy that reads the value of a tile with [valueOf].
  const MergeScoring(this.valueOf);

  /// Reads the number a tile shows.
  final int Function(TTile tile) valueOf;

  @override
  int pointsFor(
    MergeState<TTile> before,
    MergeState<TTile> after,
    List<IDomainEvent> events,
  ) {
    var points = 0;
    for (final event in events.whereType<TilesMerged>()) {
      for (final cell in event.cells) {
        points += valueOf(after.board.at(cell));
      }
    }
    return points;
  }
}
