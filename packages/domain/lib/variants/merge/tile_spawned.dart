import '../../contracts/i_mergeable.dart';
import '../../engine/events/i_domain_event.dart';
import '../../geometry/hex_coord.dart';

/// Told when a new tile appears after a valid move.
///
/// Observer pattern: the event.
final class TileSpawned<TTile extends IMergeable<TTile>>
    implements IDomainEvent {
  /// Creates the event for [tile] appearing at [at].
  const TileSpawned(this.at, this.tile);

  /// The cell where the tile appeared.
  final HexCoord at;

  /// The tile that appeared.
  final TTile tile;

  @override
  String get name => 'TileSpawned';
}
