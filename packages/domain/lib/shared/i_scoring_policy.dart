import '../engine/events/i_domain_event.dart';

/// Decides how many points a turn earns.
///
/// Strategy pattern: the strategy. Each variant has its own; the rules call it
/// from the turn template.
abstract interface class IScoringPolicy<TState> {
  /// The points earned by the turn that took the game from [before] to [after],
  /// given the [events] it produced.
  int pointsFor(TState before, TState after, List<IDomainEvent> events);
}
