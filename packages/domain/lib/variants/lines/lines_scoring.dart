import '../../engine/events/i_domain_event.dart';
import '../../shared/i_scoring_policy.dart';
import 'lines_cleared.dart';
import 'lines_config.dart';
import 'lines_state.dart';
import 'piece_placed.dart';

/// Points of one Hexa Lines turn: the cells placed plus the line bonus times
/// the number of lines cleared together.
///
/// Strategy pattern: a concrete [IScoringPolicy]. The streak multiplier is not
/// here; the factory adds it with a decorator.
final class LinesScoring implements IScoringPolicy<LinesState> {
  /// Creates the policy with the weights of [config].
  const LinesScoring(this._config);

  final LinesConfig _config;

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
    return cells * _config.pointsPerCell +
        lines * _config.pointsPerLine * lines;
  }
}
