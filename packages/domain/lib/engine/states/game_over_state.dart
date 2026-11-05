import '../../contracts/i_clonable.dart';
import '../commands/command_history.dart';
import '../commands/move_command.dart';
import '../events/move_rejected.dart';
import '../events/state_restored.dart';
import '../game_engine.dart';
import '../i_game_state.dart';
import '../match_timer.dart';
import 'i_match_state.dart';
import 'playing_state.dart';

/// The match was lost. Only undo is allowed, which makes it playable again.
///
/// State pattern: a concrete state.
final class GameOverState<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IMatchState<TCell, TMove, TState> {
  /// Creates the state.
  const GameOverState();

  static const String _reason = 'the match is over';

  @override
  String get name => 'game over';

  @override
  bool start(GameEngine<TCell, TMove, TState> engine, MatchTimer? timer) =>
      _refuse(engine, _reason);

  @override
  bool play(
    GameEngine<TCell, TMove, TState> engine,
    MoveCommand<TCell, TMove, TState> command,
    CommandHistory? history,
  ) => _refuse(engine, _reason);

  @override
  bool pause(GameEngine<TCell, TMove, TState> engine, MatchTimer? timer) =>
      _refuse(engine, _reason);

  @override
  bool resume(GameEngine<TCell, TMove, TState> engine, MatchTimer? timer) =>
      _refuse(engine, _reason);

  /// Takes the losing move back and moves to playing.
  @override
  bool undo(GameEngine<TCell, TMove, TState> engine, CommandHistory? history) {
    if (!(history?.undo() ?? false)) {
      return _refuse(engine, 'there is nothing to undo');
    }
    engine.changeState(
      PlayingState<TCell, TMove, TState>(),
      after: const [StateRestored(wasUndo: true)],
    );
    return true;
  }

  @override
  bool redo(GameEngine<TCell, TMove, TState> engine, CommandHistory? history) =>
      _refuse(engine, _reason);

  @override
  bool canUndo(CommandHistory? history) => history?.canUndo ?? false;

  @override
  bool canRedo(CommandHistory? history) => false;

  bool _refuse(GameEngine<TCell, TMove, TState> engine, String reason) {
    engine.changeState(this, before: [MoveRejected(reason)]);
    return false;
  }
}
