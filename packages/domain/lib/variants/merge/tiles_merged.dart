import '../../engine/events/i_domain_event.dart';
import '../../geometry/i_coord.dart';

/// One slide merged tiles: [cells] holds each merged tile under the position
/// it ended on, one per merge.
///
/// Create it with its tile type, as `TilesMerged<TTile>(...)`: scoring and
/// listeners find the event by that type, so one created without it would
/// score nothing and be described by nobody.
///
/// Observer pattern: a concrete event.
final class TilesMerged<TTile> implements IDomainEvent {
  /// Creates the event for the merged tiles in [cells].
  const TilesMerged(this.cells);

  /// The merged tiles, by the position each one ended on.
  final Map<ICoord, TTile> cells;

  @override
  String get name => 'TilesMerged';
}
