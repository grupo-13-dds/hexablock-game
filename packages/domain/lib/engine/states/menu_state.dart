import '../../contracts/i_clonable.dart';
import '../events/match_started.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import 'i_match_state.dart';
import 'match_action.dart';
import 'match_phase.dart';
import 'playing_state.dart';
import 'transition.dart';

/// The match has not started; it can only be started.
///
/// State pattern: a concrete state. A start starts the clock and moves to
/// [PlayingState]; every other action is refused.
final class MenuState<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IMatchState<TCell, TMove, TState> {
  /// Creates the state.
  const MenuState();

  @override
  MatchPhase get phase => MatchPhase.menu;

  @override
  Transition<TCell, TMove, TState> handle(
    IMatchContext<TCell, TMove, TState> ctx,
    MatchAction<TMove> action,
  ) {
    switch (action) {
      case StartMatch():
        ctx.timer.start();
        return Transition(
          next: PlayingState<TCell, TMove, TState>(),
          events: const [MatchStarted()],
        );
      case PauseMatch() ||
          ResumeMatch() ||
          PlayMove() ||
          UndoMove() ||
          RedoMove():
        return Transition.refused(phase, action);
    }
  }

  @override
  bool allows(
    IMatchContext<TCell, TMove, TState> ctx,
    MatchAction<TMove> action,
  ) => action is StartMatch;
}
