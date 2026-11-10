import '../../contracts/i_clonable.dart';
import '../events/i_domain_event.dart';
import '../events/move_rejected.dart';
import '../i_game_state.dart';
import 'action_result.dart';
import 'i_match_state.dart';
import 'match_action.dart';
import 'match_phase.dart';

/// What a match state decided about one action: the phase to move to, the
/// events to announce and the result to give back.
///
/// State pattern: a state returns it instead of changing the context, so
/// nothing but the engine (the context) ever changes the current state. The
/// engine announces a `MatchStateChanged` for [next] before [events].
final class Transition<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
> {
  /// A transition to [next] (or none, staying in the current phase) that
  /// announces [events] and gives back [result].
  const Transition({
    this.next,
    this.events = const [],
    this.result = const ActionResult.accepted(),
  }) : handOver = false;

  /// Switches to [next] and lets it handle the same action. It is the only
  /// way a transition sets [handOver]; its own [result] is never given back.
  const Transition.handOver(IMatchState<TCell, TMove, TState> this.next)
    : events = const [],
      result = const ActionResult.accepted(),
      handOver = true;

  /// Refuses [action] in [phase]: no next phase, a `MoveRejected` event and
  /// the rejected result, both with the technical reason
  /// `'<phase>: <action> not allowed'` (for example
  /// `'gameOver: UndoMove not allowed'`). It is not display text: the
  /// presentation layer maps a [MatchPhase] to the words a player reads.
  factory Transition.refused(MatchPhase phase, MatchAction<Object?> action) {
    final reason =
        '${phase.name}: ${switch (action) {
          StartMatch() => 'StartMatch',
          PauseMatch() => 'PauseMatch',
          ResumeMatch() => 'ResumeMatch',
          PlayMove() => 'PlayMove',
          UndoMove() => 'UndoMove',
          RedoMove() => 'RedoMove',
        }} not allowed';
    return Transition<TCell, TMove, TState>(
      events: [MoveRejected(reason)],
      result: ActionResult.rejected(reason),
    );
  }

  /// The phase to move to, or null to stay in the current one.
  final IMatchState<TCell, TMove, TState>? next;

  /// The events to announce, in order, after the phase change.
  final List<IDomainEvent> events;

  /// What the action gives back to its caller.
  final ActionResult result;

  /// Whether [next] must handle the same action right away.
  final bool handOver;
}
