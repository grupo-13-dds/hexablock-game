import '../../capabilities/i_move_counted.dart';
import '../../engine/events/i_domain_event.dart';
import '../../shared/i_scoring_policy.dart';
import 'fit_level.dart';
import 'fit_state.dart';

/// Points of one Hexa Fit turn: Fit's score is its stars (FIT-14).
///
/// Strategy pattern: a concrete [IScoringPolicy]. A turn earns nothing until
/// the winning turn, which earns [maxStars] minus the stars lost to moves
/// (FIT-13), never below 1 (FIT-12). The stars lost to time are taken by
/// `TimedScoring`, which the factory wraps around this policy, so time is
/// counted once, never here. It keeps nothing between turns: it reads the
/// moves from the read-only counter it was given.
///
/// The counter holds the moves already committed. Scoring runs inside the
/// turn, before the engine commits it and adds 1, so the move being scored
/// is not in the count yet: the policy counts `moves + 1` (FIT-10).
final class FitScoring implements IScoringPolicy<FitState> {
  /// Creates the policy for [_level], reading the moves made from [_moves].
  const FitScoring(this._level, this._moves);

  /// The stars of a level solved within every limit.
  static const int maxStars = 3;

  final FitLevel _level;
  final IMoveCounted _moves;

  @override
  int pointsFor(FitState before, FitState after, List<IDomainEvent> events) {
    if (!after.isComplete) return 0;
    // + 1: the winning move itself, which the engine commits after scoring.
    final stars = maxStars - _level.starsLostToMoves(_moves.moves + 1);
    return stars < 1 ? 1 : stars;
  }
}
