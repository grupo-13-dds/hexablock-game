import '../engine/events/i_domain_event.dart';
import '../geometry/i_coord.dart';

/// A tray piece was put on the board (Lines, Fit).
///
/// Observer pattern: an event the session publishes to its listeners.
final class PiecePlaced implements IDomainEvent {
  /// Creates the event for the tray [slot] and the board [cells] it now fills.
  const PiecePlaced(this.slot, this.cells);

  /// Tray slot the piece came from.
  final int slot;

  /// Board coordinates the piece now occupies.
  final List<ICoord> cells;

  @override
  String get name => 'PiecePlaced';
}
