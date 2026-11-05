import '../../contracts/i_clonable.dart';
import '../commands/command_history.dart';
import '../commands/move_command.dart';
import '../events/match_resumed.dart';
import '../events/move_rejected.dart';
import '../game_engine.dart';
import '../i_game_state.dart';
import '../match_timer.dart';
import 'i_match_state.dart';
import 'playing_state.dart';

/// The match is paused and its clock stopped; it can only be resumed.
///
/// State pattern: a concrete state.
final class PausedState<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IMatchState<TCell, TMove, TState> {
  /// Creates the state.
  const PausedState();

  static const String _reason = 'the match is paused';

  @override
  String get name => 'paused';

  @override
  bool start(GameEngine<TCell, TMove, TState> engine, MatchTimer? timer) =>
      _refuse(engine);

  @override
  bool play(
    GameEngine<TCell, TMove, TState> engine,
    MoveCommand<TCell, TMove, TState> command,
    CommandHistory? history,
  ) => _refuse(engine);

  @override
  bool pause(GameEngine<TCell, TMove, TState> engine, MatchTimer? timer) =>
      _refuse(engine);

  /// Restarts the clock and moves back to playing.
  @override
  bool resume(GameEngine<TCell, TMove, TState> engine, MatchTimer? timer) {
    timer?.resume();
    engine.changeState(
      PlayingState<TCell, TMove, TState>(),
      after: const [MatchResumed()],
    );
    return true;
  }

  @override
  bool undo(GameEngine<TCell, TMove, TState> engine, CommandHistory? history) =>
      _refuse(engine);

  @override
  bool redo(GameEngine<TCell, TMove, TState> engine, CommandHistory? history) =>
      _refuse(engine);

  @override
  bool canUndo(CommandHistory? history) => false;

  @override
  bool canRedo(CommandHistory? history) => false;

  bool _refuse(GameEngine<TCell, TMove, TState> engine) {
    engine.changeState(this, before: const [MoveRejected(_reason)]);
    return false;
  }
}
