import '../../contracts/i_clonable.dart';
import '../commands/i_command_history.dart';
import '../events/match_started.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import '../action_result.dart';
import 'i_match_state.dart';
import 'match_phase.dart';
import 'playing_state.dart';

/// The match has not started; it can only be started.
///
/// State pattern: a concrete state. A start moves to [PlayingState] (the
/// session starts the clock as it enters playing); every other request is
/// refused.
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
  bool get clockRuns => false;

  @override
  ActionResult start(IMatchContext<TCell, TMove, TState> ctx) =>
      ctx.transitionTo(
        PlayingState<TCell, TMove, TState>(),
        events: const [MatchStarted()],
      );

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
