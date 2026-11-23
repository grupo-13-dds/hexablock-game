import '../../engine/events/i_domain_event.dart';
import '../../geometry/i_coord.dart';

/// One or more complete lines were removed from the board in one turn.
///
/// Observer pattern: an event the session publishes to its listeners, for the
/// UI. Scoring does not read it: the rules record the lines cleared in the
/// state's `lastTurn`, which `LinesScoring` reads.
final class LinesCleared implements IDomainEvent {
  /// Creates the event for [lineCount] lines whose union is [cells].
  const LinesCleared(this.lineCount, this.cells);

  /// How many complete lines were found (a cell in two lines counts in both).
  final int lineCount;

  /// The cleared coordinates; a cell shared by two lines appears once.
  final List<ICoord> cells;

  @override
  String get name => 'LinesCleared';
}
