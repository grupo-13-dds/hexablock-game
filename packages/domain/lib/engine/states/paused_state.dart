import '../../contracts/i_clonable.dart';
import '../events/match_resumed.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import 'i_match_state.dart';
import 'match_action.dart';
import 'match_phase.dart';
import 'playing_state.dart';
import 'transition.dart';

/// The match is paused and its clock stopped; it can only be resumed.
///
/// State pattern: a concrete state. A resume restarts the clock and moves
/// back to [PlayingState]; every other action is refused.
final class PausedState<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IMatchState<TCell, TMove, TState> {
  /// Creates the state.
  const PausedState();

  @override
  MatchPhase get phase => MatchPhase.paused;

  @override
  Transition<TCell, TMove, TState> handle(
    IMatchContext<TCell, TMove, TState> ctx,
    MatchAction<TMove> action,
  ) {
    switch (action) {
      case ResumeMatch():
        ctx.timer.resume();
        return Transition(
          next: PlayingState<TCell, TMove, TState>(),
          events: const [MatchResumed()],
        );
      case StartMatch() ||
          PauseMatch() ||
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
  ) => action is ResumeMatch;
}
