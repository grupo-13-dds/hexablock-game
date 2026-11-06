import '../../contracts/i_mergeable.dart';
import '../../engine/events/i_domain_event.dart';
import '../../geometry/hex_coord.dart';

/// Told once per move that merged tiles: the tiles the merges produced and
/// where they ended up.
///
/// Observer pattern: the event. The scoring policy reads it to add up the
/// values produced.
final class TilesMerged<TTile extends IMergeable<TTile>>
    implements IDomainEvent {
  /// Creates the event for the tiles [produced], each with its cell.
  const TilesMerged(this.produced);

  /// The result of each merge with the cell where it ended.
  final List<(HexCoord, TTile)> produced;

  @override
  String get name => 'TilesMerged';
}
