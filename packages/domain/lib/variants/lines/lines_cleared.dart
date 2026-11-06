import '../../engine/events/i_domain_event.dart';
import '../../geometry/hex_coord.dart';

/// One or more complete lines were removed from the board in one turn.
///
/// Observer pattern: an event the engine publishes to its listeners. Scoring
/// reads it to compute the line bonus and the combo.
final class LinesCleared implements IDomainEvent {
  /// Creates the event for [lineCount] lines whose union is [cells].
  const LinesCleared(this.lineCount, this.cells);

  /// How many complete lines were found (a cell in two lines counts in both).
  final int lineCount;

  /// The cleared coordinates; a cell shared by two lines appears once.
  final List<HexCoord> cells;

  @override
  String get name => 'LinesCleared';
}
