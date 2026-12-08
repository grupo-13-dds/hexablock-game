import '../../../geometry/i_coord.dart';
import '../merge_tile.dart';
import 'i_merge_event.dart';
import 'i_merge_event_visitor.dart';

/// A merge made the match's first tile of the target, [tile], at [at]: it
/// wins the match, which the player may keep playing (MRG-08).
///
/// Observer pattern: an event the session publishes to its observers.
/// Visitor pattern: a concrete element of the Merge family.
final class TargetReached implements IMergeEvent {
  /// Creates the event for [tile], made at [at].
  const TargetReached(this.at, this.tile);

  /// Where the target tile was made.
  final ICoord at;

  /// The target tile.
  final MergeTile tile;

  @override
  String get name => 'TargetReached';

  @override
  void accept(IMergeEventVisitor visitor) => visitor.visitTargetReached(this);
}
