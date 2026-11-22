import '../../shared/i_scoring_policy.dart';
import 'lines_state.dart';

/// Points of one Hexa Lines turn: the cells placed plus the line bonus times
/// the number of lines cleared together (LIN-06, LIN-07), and the streak rule
/// that doubles them (LIN-08).
///
/// Strategy pattern: a concrete [IScoringPolicy]. It reads what the turn did
/// from the state's `lastTurn`. The streak multiplier is applied by a
/// decorator the factory wraps around this policy, and [streakApplies] is
/// the condition the factory hands to it, so the whole streak rule is
/// written here.
final class LinesScoring implements IScoringPolicy<LinesState> {
  /// Creates the policy with its point values.
  const LinesScoring({this.pointsPerCell = 1, this.pointsPerLine = 10})
    : assert(pointsPerCell >= 0, 'pointsPerCell must not be negative'),
      assert(pointsPerLine >= 0, 'pointsPerLine must not be negative');

  /// The multiplier the streak bonus applies to a turn's points (LIN-08).
  static const int streakFactor = 2;

  /// The streak length from which the streak multiplier applies (LIN-08).
  static const int streakThreshold = 2;

  /// Points for every cell placed.
  final int pointsPerCell;

  /// Points for every cleared line, multiplied by the number of lines cleared
  /// together (the combo).
  final int pointsPerLine;

  /// Whether the turn from [before] to [after] earns the streak multiplier:
  /// from the second clearing turn in a row (LIN-08).
  static bool streakApplies(LinesState before, LinesState after) =>
      after.streak >= streakThreshold;

  @override
  int pointsFor(LinesState before, LinesState after) {
    final turn = after.lastTurn;
    // The combo multiplier is the number of lines cleared together.
    return turn.cellsPlaced * pointsPerCell +
        turn.linesCleared * pointsPerLine * turn.linesCleared;
  }
}
