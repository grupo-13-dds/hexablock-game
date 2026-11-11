import '../../engine/events/i_domain_event.dart';
import '../../geometry/i_coord.dart';

/// One slide merged tiles: [cells] are the positions that now hold a merged
/// tile, one per merge. A listener reads each new tile from the board.
///
/// Observer pattern: a concrete event.
final class TilesMerged implements IDomainEvent {
  /// Creates the event for the merges that ended on [cells].
  const TilesMerged(this.cells);

  /// The positions of the merged tiles.
  final List<ICoord> cells;

  @override
  String get name => 'TilesMerged';
}
