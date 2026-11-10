import '../../contracts/i_clonable.dart';
import '../events/match_resumed.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import 'action_result.dart';
import 'match_actions.dart';
import 'i_match_state.dart';
import 'match_phase.dart';
import 'playing_state.dart';

/// The match is paused and its clock stopped; it can only be resumed.
///
/// State pattern: a concrete state. A resume moves back to [PlayingState]
/// (the engine restarts the clock as it enters playing); every other action
/// is refused.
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
  bool get clockRuns => false;

  @override
  ActionResult handle(
    IMatchContext<TCell, TMove, TState> ctx,
    IMatchAction<TMove> action,
  ) => switch (action) {
    ResumeMatch() => ctx.transitionTo(
      PlayingState<TCell, TMove, TState>(),
      events: const [MatchResumed()],
    ),
    _ => ctx.reject('${phase.name}: $action not allowed'),
  };
}
