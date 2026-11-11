import '../events/i_domain_event.dart';
import 'scoring_policy_decorator.dart';

/// Multiplies the points of a turn when a condition on the turn holds.
///
/// Decorator pattern: a concrete decorator. Lines' streak is one use: the
/// condition reads the streak the state carries after the turn, so the
/// decorator itself keeps nothing between turns.
final class BonusMultiplierScoring<TState>
    extends ScoringPolicyDecorator<TState> {
  /// Wraps [inner]; when a turn satisfies [when], its points are multiplied
  /// by [factor] (at least 1).
  BonusMultiplierScoring(
    super.inner, {
    required this.factor,
    required this.when,
  }) {
    if (factor < 1) {
      throw ArgumentError.value(factor, 'factor', 'must be at least 1');
    }
  }

  /// The multiplier applied to the points of a qualifying turn.
  final int factor;

  /// Decides, from the turn, whether the bonus applies.
  final bool Function(TState before, TState after, List<IDomainEvent> events)
  when;

  @override
  int pointsFor(TState before, TState after, List<IDomainEvent> events) {
    final points = super.pointsFor(before, after, events);
    return when(before, after, events) ? points * factor : points;
  }
}
