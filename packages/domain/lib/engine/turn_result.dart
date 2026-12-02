import 'action_result.dart';
import 'events/i_domain_event.dart';
import 'i_outcome.dart';

/// What one turn produced: the new state, its events, the points it earned
/// and how the match stands after it. A rejected turn carries the original
/// state, no points, no events, its [reason] and the outcome of the
/// unchanged state. Whether it was accepted, and why not, is its [verdict]:
/// the same [ActionResult] the rules' `validate` and the match's requests
/// give back.
///
/// The points are already in the state's score: the turn template adds the
/// final points (after every scoring decorator) once, then evaluates the
/// state, so [outcome] always sees the final score.
///
/// One channel per fact: the rules report a refusal only through
/// [reason]; the session is the one that announces it to listeners as a
/// `MoveRejected` event, the same way it announces refusals of its own.
///
/// [TEvent] is the game's event family (Lines' `ILinesEvent`, for example),
/// so whoever holds a game's result reads its events typed. Code that serves
/// every game, such as the match states, holds it as
/// `TurnResult<TState, IDomainEvent>` and only reads it.
final class TurnResult<TState, TEvent extends IDomainEvent> {
  /// The result of an accepted turn: the new [state], its [events], the
  /// [points] it earned and the [outcome] of the new state.
  const TurnResult.accepted({
    required this.state,
    this.events = const [],
    this.points = 0,
    required this.outcome,
  }) : verdict = const ActionResult.accepted();

  /// The result of a refused turn: the unchanged [state], the [reason] it was
  /// refused and the [outcome] of that state; no events and no points.
  TurnResult.rejected(
    String reason, {
    required this.state,
    required this.outcome,
  }) : verdict = ActionResult.rejected(reason),
       events = const [],
       points = 0;

  /// The state after the turn (the original one when rejected).
  final TState state;

  /// The events of the turn, in the order they happened.
  final List<TEvent> events;

  /// The points the turn earned.
  final int points;

  /// Whether the rules accepted the move and, if not, why.
  final ActionResult verdict;

  /// Whether the rules accepted the move.
  bool get accepted => verdict.accepted;

  /// Why the move was refused, or `'accepted'` when it was accepted.
  /// Callers branch on [accepted], never on the text.
  String get reason => verdict.reason;

  /// How the match stands in [state]: the template's evaluate step.
  final IOutcome outcome;
}
