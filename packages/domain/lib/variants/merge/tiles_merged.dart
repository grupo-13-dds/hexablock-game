import '../../engine/events/i_domain_event.dart';
import '../../geometry/i_coord.dart';
import 'merge_tile.dart';

/// One slide merged tiles: [cells] holds each merged tile under the position
/// it ended on, one per merge.
///
/// Observer pattern: a concrete event.
final class TilesMerged implements IDomainEvent {
  /// Creates the event for the merged tiles in [cells].
  const TilesMerged(this.cells);

  /// The merged tiles, by the position each one ended on.
  final Map<ICoord, MergeTile> cells;

  @override
  String get name => 'TilesMerged';
}
