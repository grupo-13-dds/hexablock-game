import '../../engine/events/i_domain_event.dart';
import '../../shared/i_scoring_policy.dart';
import 'lines_cleared.dart';
import 'lines_state.dart';
import 'piece_placed.dart';

/// Points of one Hexa Lines turn: the cells placed plus the line bonus times
/// the number of lines cleared together.
///
/// Strategy pattern: a concrete [IScoringPolicy]. The streak multiplier is not
/// here; the factory adds it with a decorator.
final class LinesScoring implements IScoringPolicy<LinesState> {
  /// Creates the policy with its point values.
  const LinesScoring({
    // TENTATIVE (OPEN-12): team to confirm
    this.pointsPerCell = 1,
    // TENTATIVE (OPEN-12): team to confirm
    this.pointsPerLine = 10,
  }) : assert(pointsPerCell >= 0, 'pointsPerCell must not be negative'),
       assert(pointsPerLine >= 0, 'pointsPerLine must not be negative');

  /// Points for every cell placed.
  final int pointsPerCell;

  /// Points for every cleared line, multiplied by the number of lines cleared
  /// together (the combo).
  final int pointsPerLine;

  @override
  int pointsFor(
    LinesState before,
    LinesState after,
    List<IDomainEvent> events,
  ) {
    var cells = 0;
    var lines = 0;
    for (final event in events) {
      if (event is PiecePlaced) cells += event.cells.length;
      if (event is LinesCleared) lines += event.lineCount;
    }
    // The combo multiplier is the number of lines cleared together.
    return cells * pointsPerCell + lines * pointsPerLine * lines;
  }
}
