import '../../contracts/i_clonable.dart';
import '../commands/i_command_history.dart';
import '../commands/move_command.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import 'i_state_transition.dart';

/// One phase of a match, handling every request the match receives in it.
///
/// State pattern: the state. The engine (the context) passes each request to
/// its current state together with what the request needs: an
/// [IStateTransition] to move the match to another phase, the
/// [IMatchContext] (the timer, the history, the rules and the live state)
/// and, for a play, the move wrapped as a command. The state does the work:
/// it runs the command, drives the timer through `ctx.timer` or the history,
/// and sets the next phase through [IStateTransition.changeState]
/// at the moment the phase changes, so a turn really passes through
/// `resolving`. A phase that refuses a request announces why with a
/// `MoveRejected` and stays as it is.
///
/// Every method returns whether the request took effect. A state knows no
/// variant and not even the engine: it sees only the transition, commands,
/// the history and the [IMatchContext].
abstract interface class IMatchState<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
> {
  /// The name of the phase.
  String get name;

  /// Starts the match.
  bool start(
    IStateTransition<TCell, TMove, TState> transition,
    IMatchContext<TCell, TMove, TState> ctx,
  );

  /// Plays the move that [command] wraps, recording it in the history of
  /// [ctx] if any.
  bool play(
    IStateTransition<TCell, TMove, TState> transition,
    MoveCommand<TCell, TMove, TState> command,
    IMatchContext<TCell, TMove, TState> ctx,
  );

  /// Pauses the match.
  bool pause(
    IStateTransition<TCell, TMove, TState> transition,
    IMatchContext<TCell, TMove, TState> ctx,
  );

  /// Continues a paused match.
  bool resume(
    IStateTransition<TCell, TMove, TState> transition,
    IMatchContext<TCell, TMove, TState> ctx,
  );

  /// Takes the last move back, through the history of [ctx].
  bool undo(
    IStateTransition<TCell, TMove, TState> transition,
    IMatchContext<TCell, TMove, TState> ctx,
  );

  /// Puts the last taken-back move back, through the history of [ctx].
  bool redo(
    IStateTransition<TCell, TMove, TState> transition,
    IMatchContext<TCell, TMove, TState> ctx,
  );

  /// Whether [undo] would take a move back in this phase.
  bool canUndo(ICommandHistory? history);

  /// Whether [redo] would play a taken-back move again in this phase.
  bool canRedo(ICommandHistory? history);
}
