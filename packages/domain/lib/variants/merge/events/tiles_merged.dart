import '../../../geometry/i_coord.dart';
import '../merge_tile.dart';
import 'i_merge_event.dart';
import 'i_merge_event_visitor.dart';

/// One slide merged tiles: [cells] holds each merged tile under the position
/// it ended on, one per merge.
///
/// Observer pattern: an event the session publishes to its observers.
/// Visitor pattern: a concrete element of the Merge family.
final class TilesMerged implements IMergeEvent {
  /// Creates the event for the merged tiles in [cells].
  const TilesMerged(this.cells);

  /// The merged tiles, by the position each one ended on.
  final Map<ICoord, MergeTile> cells;

  @override
  String get name => 'TilesMerged';

  @override
  void accept(IMergeEventVisitor visitor) => visitor.visitMerged(this);
}
