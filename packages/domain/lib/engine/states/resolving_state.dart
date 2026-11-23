import '../../contracts/i_clonable.dart';
import '../commands/i_command_history.dart';
import '../events/points_scored.dart';
import '../events/state_restored.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import '../action_result.dart';
import 'i_match_state.dart';
import 'match_phase.dart';
import 'playing_state.dart';

/// A play, an undo or a redo is being resolved: the one place where the
/// board changes.
///
/// State pattern: a concrete state. [PlayingState] calls [resolvePlay],
/// [resolveUndo] or [resolveRedo]; each one enters this phase, changes the
/// board and hands the match to the outcome the rules give (`IOutcome`),
/// which leaves for playing, victory or game over with the turn's events.
/// This state never switches over outcomes. If the rules throw, the match
/// goes back to playing and the error reaches the caller.
///
/// A play reaches the board only through `ctx.playTurn`: the session runs
/// the move as a command on its engine, counts it and, when it has undo,
/// records it. This state never creates a command nor touches a history on
/// a play; an undo or a redo receives the history from the session.
///
/// It refuses every request, as every state must answer them all, but in
/// practice none reaches it. The phase is entered and left inside one
/// request, and the only code that runs in between is the rules, which
/// cannot reach the session, and the listeners, which hear the turn's
/// events in this phase and whose requests the session refuses itself
/// while it is announcing events ('the match is announcing events', with no
/// `MoveRejected`). That guard in each session is what stops a listener
/// from starting another turn.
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
  ActionResult undo(
    IMatchContext<TCell, TMove, TState> ctx,
    ICommandHistory history,
  ) => ctx.reject('${phase.name}: undo not allowed');

  @override
  ActionResult redo(
    IMatchContext<TCell, TMove, TState> ctx,
    ICommandHistory history,
  ) => ctx.reject('${phase.name}: redo not allowed');

  /// Plays [move], which `PlayingState` has already validated, through
  /// `ctx.playTurn`, so the rules take the turn once (apply, resolve, score,
  /// replenish, evaluate). A move the rules still refuse (a rule that checks
  /// more than `validate` does) has already been taken back on the board;
  /// the match goes back to playing and refuses it with the rules' reason.
  ActionResult resolvePlay(
    IMatchContext<TCell, TMove, TState> ctx,
    TMove move,
  ) {
    ctx.transitionTo(this);
    try {
      final result = ctx.playTurn(move);
      if (!result.accepted) {
        ctx.transitionTo(PlayingState<TCell, TMove, TState>());
        return ctx.reject(result.reason);
      }
      return result.outcome.leave(ctx, [
        ...result.events,
        if (result.points != 0) PointsScored(result.points, result.state.score),
      ]);
    } catch (_) {
      ctx.transitionTo(PlayingState<TCell, TMove, TState>());
      rethrow;
    }
  }

  /// Takes the last move back through [history]. `PlayingState` calls it
  /// only when the history has one to take back.
  ActionResult resolveUndo(
    IMatchContext<TCell, TMove, TState> ctx,
    ICommandHistory history,
  ) {
    ctx.transitionTo(this);
    try {
      history.undo();
      return ctx.rules.evaluate(ctx.state).leave(ctx, const [
        StateRestored(wasUndo: true),
      ]);
    } catch (_) {
      ctx.transitionTo(PlayingState<TCell, TMove, TState>());
      rethrow;
    }
  }

  /// Puts the last taken-back move back through [history]. `PlayingState`
  /// calls it only when the history has one to put back.
  ActionResult resolveRedo(
    IMatchContext<TCell, TMove, TState> ctx,
    ICommandHistory history,
  ) {
    ctx.transitionTo(this);
    try {
      history.redo();
      return ctx.rules.evaluate(ctx.state).leave(ctx, const [
        StateRestored(wasUndo: false),
      ]);
    } catch (_) {
      ctx.transitionTo(PlayingState<TCell, TMove, TState>());
      rethrow;
    }
  }
}
