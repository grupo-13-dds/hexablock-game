import '../../contracts/i_clonable.dart';
import '../commands/i_command_history.dart';
import '../events/match_resumed.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import '../action_result.dart';
import 'i_match_state.dart';
import 'match_phase.dart';
import 'playing_state.dart';

/// The match is paused and its clock stopped; it can only be resumed.
///
/// State pattern: a concrete state. A resume moves back to [PlayingState]
/// (the session restarts the clock as it enters playing); every other request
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
  ActionResult resume(IMatchContext<TCell, TMove, TState> ctx) =>
      ctx.transitionTo(
        PlayingState<TCell, TMove, TState>(),
        events: const [MatchResumed()],
      );

  @override
  ActionResult start(IMatchContext<TCell, TMove, TState> ctx) =>
      ctx.reject('${phase.name}: start not allowed');

  @override
  ActionResult pause(IMatchContext<TCell, TMove, TState> ctx) =>
      ctx.reject('${phase.name}: pause not allowed');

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
