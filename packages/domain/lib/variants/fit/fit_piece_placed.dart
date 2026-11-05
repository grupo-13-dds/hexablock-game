import '../../engine/events/i_domain_event.dart';
import '../../geometry/hex_coord.dart';

/// A piece was put into the figure.
///
/// Observer pattern: an event the engine publishes to its listeners.
final class FitPiecePlaced implements IDomainEvent {
  /// Creates the event for the tray [slot] and the board [cells] it now fills.
  const FitPiecePlaced(this.slot, this.cells);

  /// Tray slot the piece came from.
  final int slot;

  /// Board coordinates the piece now covers.
  final List<HexCoord> cells;

  @override
  String get name => 'FitPiecePlaced';
}
