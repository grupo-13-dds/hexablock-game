import '../../shared/i_scoring_policy.dart';
import '../events/i_domain_event.dart';

/// Wraps a scoring policy to change the points it gives, forwarding the rest.
///
/// Decorator pattern: the base decorator. It implements [IScoringPolicy] and
/// holds another one, so decorators stack on any variant's policy. A
/// decorator only returns points: the turn template adds them to the score
/// once, so a decorator never rebuilds a turn's result. Like every policy, a
/// decorator keeps nothing between turns.
abstract base class ScoringPolicyDecorator<TState>
    implements IScoringPolicy<TState> {
  /// Wraps [inner].
  ScoringPolicyDecorator(this.inner);

  /// The policy this decorator wraps.
  final IScoringPolicy<TState> inner;

  @override
  int pointsFor(TState before, TState after, List<IDomainEvent> events) =>
      inner.pointsFor(before, after, events);
}
