import '../../contracts/i_clonable.dart';
import '../commands/command_history.dart';
import '../commands/move_command.dart';
import '../events/match_paused.dart';
import '../events/move_rejected.dart';
import '../events/state_restored.dart';
import '../game_engine.dart';
import '../i_game_state.dart';
import '../match_timer.dart';
import 'i_match_state.dart';
import 'paused_state.dart';
import 'resolving_state.dart';

/// The match is running and waits for the next move.
///
/// State pattern: a concrete state. A play or a redo first moves the match to
/// [ResolvingState], which then runs the turn; a pause stops the clock.
final class PlayingState<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IMatchState<TCell, TMove, TState> {
  /// Creates the state.
  const PlayingState();

  static const String _reason = 'the match is already running';

  @override
  String get name => 'playing';

  @override
  bool start(GameEngine<TCell, TMove, TState> engine, MatchTimer? timer) =>
      _refuse(engine, _reason);

  /// Moves to resolving, which runs the turn.
  @override
  bool play(
    GameEngine<TCell, TMove, TState> engine,
    MoveCommand<TCell, TMove, TState> command,
    CommandHistory? history,
  ) {
    final resolving = ResolvingState<TCell, TMove, TState>();
    engine.changeState(resolving);
    return resolving.resolve(engine, command, history);
  }

  /// Stops the clock and moves to paused.
  @override
  bool pause(GameEngine<TCell, TMove, TState> engine, MatchTimer? timer) {
    timer?.pause();
    engine.changeState(
      PausedState<TCell, TMove, TState>(),
      after: const [MatchPaused()],
    );
    return true;
  }

  @override
  bool resume(GameEngine<TCell, TMove, TState> engine, MatchTimer? timer) =>
      _refuse(engine, _reason);

  /// Takes the last move back and keeps playing.
  @override
  bool undo(GameEngine<TCell, TMove, TState> engine, CommandHistory? history) {
    if (!(history?.undo() ?? false)) {
      return _refuse(engine, 'there is nothing to undo');
    }
    engine.changeState(this, after: const [StateRestored(wasUndo: true)]);
    return true;
  }

  /// Moves to resolving, which plays the taken-back move again.
  @override
  bool redo(GameEngine<TCell, TMove, TState> engine, CommandHistory? history) {
    if (history == null || !history.canRedo) {
      return _refuse(engine, 'there is nothing to redo');
    }
    final resolving = ResolvingState<TCell, TMove, TState>();
    engine.changeState(resolving);
    return resolving.replay(engine, history);
  }

  @override
  bool canUndo(CommandHistory? history) => history?.canUndo ?? false;

  @override
  bool canRedo(CommandHistory? history) => history?.canRedo ?? false;

  bool _refuse(GameEngine<TCell, TMove, TState> engine, String reason) {
    engine.changeState(this, before: [MoveRejected(reason)]);
    return false;
  }
}
