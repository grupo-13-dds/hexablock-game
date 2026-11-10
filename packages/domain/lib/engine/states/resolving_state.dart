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
import 'action_result.dart';
import 'game_over_state.dart';
import 'match_actions.dart';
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
/// events. While the match is here, [handle] refuses every action, so a
/// listener that acts on the phase change cannot start another turn. If the
/// rules throw, the match goes back to playing and the error reaches the
/// caller.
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
  ActionResult handle(
    IMatchContext<TCell, TMove, TState> ctx,
    IMatchAction<TMove> action,
  ) => ctx.reject('${phase.name}: $action not allowed');

  /// Plays [move]: runs it as a [MoveCommand] through the history, so the
  /// rules take the turn once (validate, apply, resolve, evaluate). A move
  /// the rules reject has already been taken back by the command; the match
  /// goes back to playing and refuses it with the rules' reason.
  ActionResult resolvePlay(
    IMatchContext<TCell, TMove, TState> ctx,
    TMove move,
  ) {
    ctx.transitionTo(this);
    try {
      final command = MoveCommand<TCell, TMove, TState>(ctx, move);
      ctx.history.run(command);
      final result = command.result!;
      final rejection = result.rejection;
      if (rejection != null) {
        ctx.transitionTo(PlayingState<TCell, TMove, TState>());
        return ctx.reject(rejection);
      }
      return _leaveResolving(ctx, result.outcome, [
        ...result.events,
        if (result.points != 0) PointsScored(result.points, result.state.score),
      ]);
    } catch (_) {
      ctx.transitionTo(PlayingState<TCell, TMove, TState>());
      rethrow;
    }
  }

  /// Takes the last move back through the history. If the history has
  /// nothing to take back, the match goes back to playing and refuses it,
  /// with no `StateRestored`.
  ActionResult resolveUndo(IMatchContext<TCell, TMove, TState> ctx) {
    ctx.transitionTo(this);
    try {
      if (!ctx.history.undo()) {
        ctx.transitionTo(PlayingState<TCell, TMove, TState>());
        return ctx.reject('there is nothing to undo');
      }
      return _leaveResolving(ctx, ctx.rules.evaluate(ctx.state), const [
        StateRestored(wasUndo: true),
      ]);
    } catch (_) {
      ctx.transitionTo(PlayingState<TCell, TMove, TState>());
      rethrow;
    }
  }

  /// Puts the last taken-back move back through the history. If the history
  /// has nothing to put back, the match goes back to playing and refuses it,
  /// with no `StateRestored`.
  ActionResult resolveRedo(IMatchContext<TCell, TMove, TState> ctx) {
    ctx.transitionTo(this);
    try {
      if (!ctx.history.redo()) {
        ctx.transitionTo(PlayingState<TCell, TMove, TState>());
        return ctx.reject('there is nothing to redo');
      }
      return _leaveResolving(ctx, ctx.rules.evaluate(ctx.state), const [
        StateRestored(wasUndo: false),
      ]);
    } catch (_) {
      ctx.transitionTo(PlayingState<TCell, TMove, TState>());
      rethrow;
    }
  }

  /// Leaves this phase for the one [outcome] names, announcing [events] and,
  /// when the match ends, `MatchWon` or `MatchLost` with the score.
  ActionResult _leaveResolving(
    IMatchContext<TCell, TMove, TState> ctx,
    Outcome outcome,
    List<IDomainEvent> events,
  ) {
    final score = ctx.state.score;
    return switch (outcome) {
      Outcome.playing => ctx.transitionTo(
        PlayingState<TCell, TMove, TState>(),
        events: events,
      ),
      Outcome.won => ctx.transitionTo(
        VictoryState<TCell, TMove, TState>(),
        events: [...events, MatchWon(score)],
      ),
      Outcome.lost => ctx.transitionTo(
        GameOverState<TCell, TMove, TState>(),
        events: [...events, MatchLost(score)],
      ),
    };
  }
}
