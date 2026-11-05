import '../../contracts/i_clonable.dart';
import '../commands/command_history.dart';
import '../commands/move_command.dart';
import '../events/match_started.dart';
import '../events/move_rejected.dart';
import '../game_engine.dart';
import '../i_game_state.dart';
import '../match_timer.dart';
import 'i_match_state.dart';
import 'playing_state.dart';

/// The match has not started; it can only be started.
///
/// State pattern: a concrete state.
final class MenuState<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IMatchState<TCell, TMove, TState> {
  /// Creates the state.
  const MenuState();

  static const String _reason = 'the match has not started';

  @override
  String get name => 'menu';

  /// Starts the clock and moves to playing.
  @override
  bool start(GameEngine<TCell, TMove, TState> engine, MatchTimer? timer) {
    timer?.start();
    engine.changeState(
      PlayingState<TCell, TMove, TState>(),
      after: const [MatchStarted()],
    );
    return true;
  }

  @override
  bool play(
    GameEngine<TCell, TMove, TState> engine,
    MoveCommand<TCell, TMove, TState> command,
    CommandHistory? history,
  ) => _refuse(engine);

  @override
  bool pause(GameEngine<TCell, TMove, TState> engine, MatchTimer? timer) =>
      _refuse(engine);

  @override
  bool resume(GameEngine<TCell, TMove, TState> engine, MatchTimer? timer) =>
      _refuse(engine);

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
