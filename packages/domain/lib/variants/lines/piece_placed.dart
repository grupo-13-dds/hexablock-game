import '../../engine/events/i_domain_event.dart';
import '../../geometry/hex_coord.dart';

/// A piece was put on the board.
///
/// Observer pattern: an event the engine publishes to its listeners. Scoring
/// reads it to count the cells placed.
final class PiecePlaced implements IDomainEvent {
  /// Creates the event for the tray [slot] and the board [cells] it now fills.
  const PiecePlaced(this.slot, this.cells);

  /// Tray slot the piece came from.
  final int slot;

  /// Board coordinates the piece now occupies.
  final List<HexCoord> cells;

  @override
  String get name => 'PiecePlaced';
}
