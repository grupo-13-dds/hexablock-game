import '../../contracts/i_clonable.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import 'action_result.dart';
import 'match_actions.dart';
import 'i_match_state.dart';
import 'match_phase.dart';

/// The match was lost. This is final: every action is refused, undo and redo
/// included.
///
/// State pattern: a concrete state, the last one of the match. A new game,
/// a retry or the next level is a new engine.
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
  ActionResult handle(
    IMatchContext<TCell, TMove, TState> ctx,
    IMatchAction<TMove> action,
  ) => ctx.reject('${phase.name}: $action not allowed');
}
