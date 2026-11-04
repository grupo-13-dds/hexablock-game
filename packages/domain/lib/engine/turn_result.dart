import 'events/i_domain_event.dart';
import 'outcome.dart';

/// What one turn produced: the new state, its events, the points and the
/// outcome. A rejected turn carries the original state and no points.
final class TurnResult<TState> {
  /// Creates the result of a turn.
  const TurnResult({
    required this.state,
    this.events = const [],
    this.points = 0,
    this.outcome = Outcome.playing,
    this.accepted = true,
    this.rejection,
  });

  /// The state after the turn (the original one when rejected).
  final TState state;

  /// The events of the turn, in the order they happened.
  final List<IDomainEvent> events;

  /// The points the turn earned.
  final int points;

  /// How the match stands after the turn.
  final Outcome outcome;

  /// Whether the rules accepted the move.
  final bool accepted;

  /// Why the move was refused; null when accepted.
  final String? rejection;
}
