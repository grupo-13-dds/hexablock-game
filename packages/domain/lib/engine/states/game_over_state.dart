import '../../contracts/i_clonable.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import 'i_match_state.dart';
import 'match_action.dart';
import 'match_phase.dart';
import 'transition.dart';

/// The match was lost. This is final: every action is refused, undo and
/// redo included, and nothing is allowed.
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
  Transition<TCell, TMove, TState> handle(
    IMatchContext<TCell, TMove, TState> ctx,
    MatchAction<TMove> action,
  ) => Transition.refused(phase, action);

  @override
  bool allows(
    IMatchContext<TCell, TMove, TState> ctx,
    MatchAction<TMove> action,
  ) => false;
}
