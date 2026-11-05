import '../../contracts/i_clonable.dart';
import '../commands/command_history.dart';
import '../commands/move_command.dart';
import '../game_engine.dart';
import '../i_game_state.dart';
import '../match_timer.dart';

/// One phase of a match, handling every request the match receives in it.
///
/// State pattern: the state. The engine (the context) passes each request to
/// its current state together with what the request needs: itself, the
/// timer, the move wrapped as a command, the history. The state does the
/// work: it runs the command, drives the timer or the history, and sets the
/// next phase on the engine with [GameEngine.changeState] at the moment the
/// phase changes, so a turn really passes through `resolving`. A phase that
/// refuses a request announces why with a `MoveRejected` and stays as it is.
///
/// Every method returns whether the request took effect. A state knows no
/// variant: it sees only the generic engine, commands and history.
abstract interface class IMatchState<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
> {
  /// The name of the phase.
  String get name;

  /// Starts the match.
  bool start(GameEngine<TCell, TMove, TState> engine, MatchTimer? timer);

  /// Plays the move that [command] wraps, recording it in [history] if any.
  bool play(
    GameEngine<TCell, TMove, TState> engine,
    MoveCommand<TCell, TMove, TState> command,
    CommandHistory? history,
  );

  /// Pauses the match.
  bool pause(GameEngine<TCell, TMove, TState> engine, MatchTimer? timer);

  /// Continues a paused match.
  bool resume(GameEngine<TCell, TMove, TState> engine, MatchTimer? timer);

  /// Takes the last move back.
  bool undo(GameEngine<TCell, TMove, TState> engine, CommandHistory? history);

  /// Plays the last taken-back move again.
  bool redo(GameEngine<TCell, TMove, TState> engine, CommandHistory? history);

  /// Whether [undo] would take a move back in this phase.
  bool canUndo(CommandHistory? history);

  /// Whether [redo] would play a taken-back move again in this phase.
  bool canRedo(CommandHistory? history);
}
