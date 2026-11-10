import '../../contracts/i_clonable.dart';
import '../commands/i_command_history.dart';
import '../commands/move_command.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import '../match_timer.dart';
import 'i_state_transition.dart';

/// One phase of a match, handling every request the match receives in it.
///
/// State pattern: the state. The engine (the context) passes each request to
/// its current state together with what the request needs: an
/// [IStateTransition] to move the match to another phase, the timer, the move
/// wrapped as a command, the history, or the match context for undo and
/// redo. The state does the work: it runs the command, drives the timer or
/// the history, and sets the next phase through [IStateTransition.changeState]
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
    MatchTimer? timer,
  );

  /// Plays the move that [command] wraps, recording it in [history] if any.
  bool play(
    IStateTransition<TCell, TMove, TState> transition,
    MoveCommand<TCell, TMove, TState> command,
    ICommandHistory? history,
    MatchTimer? timer,
  );

  /// Pauses the match.
  bool pause(
    IStateTransition<TCell, TMove, TState> transition,
    MatchTimer? timer,
  );

  /// Continues a paused match.
  bool resume(
    IStateTransition<TCell, TMove, TState> transition,
    MatchTimer? timer,
  );

  /// Takes the last move back, through the history of [ctx].
  bool undo(
    IStateTransition<TCell, TMove, TState> transition,
    IMatchContext<TCell, TMove, TState> ctx,
    MatchTimer? timer,
  );

  /// Puts the last taken-back move back, through the history of [ctx].
  bool redo(
    IStateTransition<TCell, TMove, TState> transition,
    IMatchContext<TCell, TMove, TState> ctx,
    MatchTimer? timer,
  );

  /// Whether [undo] would take a move back in this phase.
  bool canUndo(ICommandHistory? history);

  /// Whether [redo] would play a taken-back move again in this phase.
  bool canRedo(ICommandHistory? history);
}
