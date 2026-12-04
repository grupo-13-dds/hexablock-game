import '../../../geometry/i_coord.dart';
import '../merge_tile.dart';
import 'i_merge_event.dart';
import 'i_merge_event_visitor.dart';

/// A new tile appeared after a valid move.
///
/// Observer pattern: an event the session publishes to its observers.
/// Visitor pattern: a concrete element of the Merge family.
final class TileSpawned implements IMergeEvent {
  /// Creates the event for [tile] appearing at [at].
  const TileSpawned(this.at, this.tile);

  /// The cell where the tile appeared.
  final ICoord at;

  /// The tile that appeared.
  final MergeTile tile;

  @override
  String get name => 'TileSpawned';

  @override
  void accept(IMergeEventVisitor visitor) => visitor.visitSpawned(this);
}
