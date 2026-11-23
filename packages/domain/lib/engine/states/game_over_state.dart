import '../../contracts/i_clonable.dart';
import '../commands/i_command_history.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import '../action_result.dart';
import 'i_match_state.dart';
import 'match_phase.dart';

/// The match was lost. This is final: every request is refused, undo and redo
/// included.
///
/// State pattern: a concrete state, the last one of the match. A new game,
/// a retry or the next level is a new session.
final class GameOverState<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IMatchState<TCell, TMove, TState> {
  /// Creates the state.
  const GameOverState();

  @override
  MatchPhase get phase => MatchPhase.gameOver;

  @override
  bool get clockRuns => false;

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
}
