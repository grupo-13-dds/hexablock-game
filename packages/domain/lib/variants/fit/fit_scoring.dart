import '../../capabilities/i_move_counted.dart';
import '../../shared/i_scoring_policy.dart';
import 'fit_state.dart';
import 'star_brackets.dart';

/// The stars of a Hexa Fit level: Fit's score is its stars (FIT-14).
///
/// Strategy pattern: a concrete [IScoringPolicy]. A turn earns nothing until
/// the winning turn, which earns [maxStars] minus the stars lost to moves
/// (FIT-13). The stars lost to time are taken by [starsAfterTime], which the
/// factory hands to the `TimedScoring` decorator it wraps around this
/// policy, so time is counted once and every star rule is written here. It
/// keeps nothing between turns: it reads the moves from the read-only counter
/// it was given.
///
/// The counter holds the moves already committed. Scoring runs inside the
/// turn, before the engine commits it and adds 1, so the move being scored
/// is not in the count yet: the policy counts `moves + 1` (FIT-10).
final class FitScoring implements IScoringPolicy<FitState> {
  /// Creates the policy for a level with [_brackets], reading the moves made
  /// from [_moves].
  const FitScoring(this._brackets, this._moves);

  /// The stars of a level solved within every limit.
  static const int maxStars = 3;

  final StarBrackets _brackets;
  final IMoveCounted _moves;

  @override
  int pointsFor(FitState before, FitState after) {
    if (!after.isComplete) return 0;
    // + 1: the winning move itself, which the engine commits after scoring.
    return maxStars - _starsLostToMoves(_moves.moves + 1);
  }

  /// The stars a turn keeps after the time penalty for [elapsed] (FIT-13):
  /// never fewer than one once the level is won (FIT-12), and nothing for a
  /// turn that won nothing ([stars] is 0).
  int starsAfterTime(int stars, Duration elapsed) {
    if (stars == 0) return 0;
    final left = stars - _starsLostToTime(elapsed);
    return left < 1 ? 1 : left;
  }

  /// The stars lost to [moves]: 0, 1 or 2.
  int _starsLostToMoves(int moves) {
    if (moves > _brackets.secondMoveLimit) return 2;
    if (moves > _brackets.minimumMoves) return 1;
    return 0;
  }

  /// The stars lost to the playing time [elapsed]: 0, 1 or 2.
  int _starsLostToTime(Duration elapsed) {
    if (elapsed > _brackets.secondTimeLimit) return 2;
    if (elapsed > _brackets.firstTimeLimit) return 1;
    return 0;
  }
}
