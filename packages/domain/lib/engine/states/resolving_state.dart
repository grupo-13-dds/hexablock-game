import '../../contracts/i_clonable.dart';
import '../commands/move_command.dart';
import '../events/i_domain_event.dart';
import '../events/match_lost.dart';
import '../events/match_won.dart';
import '../events/points_scored.dart';
import '../events/state_restored.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import '../outcome.dart';
import '../action_result.dart';
import 'game_over_state.dart';
import 'i_match_state.dart';
import 'match_phase.dart';
import 'playing_state.dart';
import 'victory_state.dart';

/// A play, an undo or a redo is being resolved: the one place where the
/// board changes.
///
/// State pattern: a concrete state. [PlayingState] calls [resolvePlay],
/// [resolveUndo] or [resolveRedo]; each one enters this phase, changes the
/// board and leaves for playing, victory or game over with the turn's
/// events. If the rules throw, the match goes back to playing and the error
/// reaches the caller.
///
/// It refuses every request, as every state must answer them all, but in
/// practice none reaches it. The phase is entered and left inside one
/// request, and the only code that runs in between is the rules, which
/// cannot reach the engine, and the listeners, which hear the turn's events
/// in this phase and whose requests the engine refuses itself while it is
/// announcing events ('the
/// match is announcing events', with no `MoveRejected`). That guard in
/// `GameEngine` is what stops a listener from starting another turn.
final class ResolvingState<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IMatchState<TCell, TMove, TState> {
  /// Creates the state.
  const ResolvingState();

  @override
  MatchPhase get phase => MatchPhase.resolving;

  @override
  bool get clockRuns => true;

  @override
  ActionResult start(IMatchContext<TCell, TMove, TState> ctx) =>
      ctx.reject('${phase.name}: start not allowed');

  @override
  ActionResult pause(IMatchContext<TCell, TMove, TState> ctx) =>
      ctx.reject('${phase.name}: pause not allowed');

  @override
  ActionResult resume(IMatchContext<TCell, TMove, TState> ctx) =>
      ctx.reject('${phase.name}: resume not allowed');

  @override
  ActionResult play(IMatchContext<TCell, TMove, TState> ctx, TMove move) =>
      ctx.reject('${phase.name}: play not allowed');

  @override
  ActionResult undo(IMatchContext<TCell, TMove, TState> ctx) =>
      ctx.reject('${phase.name}: undo not allowed');

  @override
  ActionResult redo(IMatchContext<TCell, TMove, TState> ctx) =>
      ctx.reject('${phase.name}: redo not allowed');

  /// Plays [move], which `PlayingState` has already validated: runs it as a
  /// [MoveCommand], so the rules take the turn once (apply, resolve, score,
  /// replenish, evaluate), and records it in the history only when it was
  /// accepted. A move the rules still refuse (a rule that checks more than
  /// `validate` does) has already been taken back by the command; the match
  /// goes back to playing and refuses it with the rules' reason.
  ActionResult resolvePlay(
    IMatchContext<TCell, TMove, TState> ctx,
    TMove move,
  ) {
    ctx.transitionTo(this);
    try {
      final command = MoveCommand<TCell, TMove, TState>(ctx, move);
      final result = command.execute();
      if (!result.accepted) {
        ctx.transitionTo(PlayingState<TCell, TMove, TState>());
        return ctx.reject(result.reason);
      }
      ctx.history.record(command);
      return _leaveResolving(ctx, result.outcome, [
        ...result.events,
        if (result.points != 0) PointsScored(result.points, result.state.score),
      ]);
    } catch (_) {
      ctx.transitionTo(PlayingState<TCell, TMove, TState>());
      rethrow;
    }
  }

  /// Takes the last move back through the history. `PlayingState` calls it
  /// only when the history has one to take back.
  ActionResult resolveUndo(IMatchContext<TCell, TMove, TState> ctx) {
    ctx.transitionTo(this);
    try {
      ctx.history.undo();
      return _leaveResolving(ctx, ctx.rules.evaluate(ctx.state), const [
        StateRestored(wasUndo: true),
      ]);
    } catch (_) {
      ctx.transitionTo(PlayingState<TCell, TMove, TState>());
      rethrow;
    }
  }

  /// Puts the last taken-back move back through the history. `PlayingState`
  /// calls it only when the history has one to put back.
  ActionResult resolveRedo(IMatchContext<TCell, TMove, TState> ctx) {
    ctx.transitionTo(this);
    try {
      ctx.history.redo();
      return _leaveResolving(ctx, ctx.rules.evaluate(ctx.state), const [
        StateRestored(wasUndo: false),
      ]);
    } catch (_) {
      ctx.transitionTo(PlayingState<TCell, TMove, TState>());
      rethrow;
    }
  }

  /// Leaves this phase for the one [outcome] names, announcing [events] and,
  /// when the match ends, `MatchWon` or `MatchLost` with the result the rules
  /// conclude.
  ActionResult _leaveResolving(
    IMatchContext<TCell, TMove, TState> ctx,
    Outcome outcome,
    List<IDomainEvent> events,
  ) {
    return switch (outcome) {
      Outcome.playing => ctx.transitionTo(
        PlayingState<TCell, TMove, TState>(),
        events: events,
      ),
      Outcome.won => ctx.transitionTo(
        VictoryState<TCell, TMove, TState>(),
        events: [
          ...events,
          MatchWon(ctx.rules.conclude(ctx.state, ctx.elapsed)),
        ],
      ),
      Outcome.lost => ctx.transitionTo(
        GameOverState<TCell, TMove, TState>(),
        events: [
          ...events,
          MatchLost(ctx.rules.conclude(ctx.state, ctx.elapsed)),
        ],
      ),
    };
  }
}
