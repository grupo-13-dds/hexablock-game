import '../../contracts/i_clonable.dart';
import '../commands/i_command_history.dart';
import '../events/match_paused.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import '../action_result.dart';
import 'i_match_state.dart';
import 'match_phase.dart';
import 'paused_state.dart';
import 'resolving_state.dart';

/// The match is running and waits for the next move.
///
/// State pattern: a concrete state. It filters every request: a move the
/// rules do not accept is refused here with the rules' reason, and an undo
/// or a redo is refused when the history the session handed in has nothing
/// to take back or put back. An accepted one goes to [ResolvingState],
/// which resolves it. A pause moves to
/// [PausedState]; a start or a resume is refused.
final class PlayingState<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IMatchState<TCell, TMove, TState> {
  /// Creates the state.
  const PlayingState();

  @override
  MatchPhase get phase => MatchPhase.playing;

  @override
  bool get clockRuns => true;

  @override
  ActionResult play(IMatchContext<TCell, TMove, TState> ctx, TMove move) {
    final check = ctx.rules.validate(ctx.state, move);
    return check.accepted
        ? ResolvingState<TCell, TMove, TState>().resolvePlay(ctx, move)
        : ctx.reject(check.reason);
  }

  @override
  ActionResult undo(
    IMatchContext<TCell, TMove, TState> ctx,
    ICommandHistory history,
  ) => history.canUndo
      ? ResolvingState<TCell, TMove, TState>().resolveUndo(ctx, history)
      : ctx.reject('no move to undo');

  @override
  ActionResult redo(
    IMatchContext<TCell, TMove, TState> ctx,
    ICommandHistory history,
  ) => history.canRedo
      ? ResolvingState<TCell, TMove, TState>().resolveRedo(ctx, history)
      : ctx.reject('no move to redo');

  @override
  ActionResult pause(IMatchContext<TCell, TMove, TState> ctx) =>
      ctx.transitionTo(
        PausedState<TCell, TMove, TState>(),
        events: const [MatchPaused()],
      );

  @override
  ActionResult start(IMatchContext<TCell, TMove, TState> ctx) =>
      ctx.reject('${phase.name}: start not allowed');

  @override
  ActionResult resume(IMatchContext<TCell, TMove, TState> ctx) =>
      ctx.reject('${phase.name}: resume not allowed');
}
