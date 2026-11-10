import 'events/i_domain_event.dart';
import 'outcome.dart';

/// What one turn produced: the new state, its events, the points it earned
/// and how the match stands after it. A rejected turn carries the original
/// state, no points, no events, its [rejection] reason and the outcome of the
/// unchanged state.
///
/// The points are already in the state's score: the turn template adds the
/// final points (after every scoring decorator) once, then evaluates the
/// state, so [outcome] always sees the final score.
///
/// One channel per fact: the rules report a refusal only through
/// [rejection]; the engine is the one that announces it to listeners as a
/// `MoveRejected` event, the same way it announces refusals of its own.
final class TurnResult<TState> {
  /// Creates the result of a turn.
  const TurnResult({
    required this.state,
    this.events = const [],
    this.points = 0,
    this.rejection,
    required this.outcome,
  });

  /// The state after the turn (the original one when rejected).
  final TState state;

  /// The events of the turn, in the order they happened.
  final List<IDomainEvent> events;

  /// The points the turn earned.
  final int points;

  /// Why the move was refused; null when accepted.
  final String? rejection;

  /// How the match stands in [state]: the template's evaluate step.
  final Outcome outcome;

  /// Whether the rules accepted the move.
  bool get accepted => rejection == null;
}
