import '../../engine/events/i_domain_event.dart';
import '../../geometry/i_coord.dart';
import 'merge_tile.dart';

/// Told when a new tile appears after a valid move.
///
/// Observer pattern: the event.
final class TileSpawned implements IDomainEvent {
  /// Creates the event for [tile] appearing at [at].
  const TileSpawned(this.at, this.tile);

  /// The cell where the tile appeared.
  final ICoord at;

  /// The tile that appeared.
  final MergeTile tile;

  @override
  String get name => 'TileSpawned';
}
