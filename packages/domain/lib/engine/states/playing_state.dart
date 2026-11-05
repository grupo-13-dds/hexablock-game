import '../../contracts/i_clonable.dart';
import '../commands/command_history.dart';
import '../commands/move_command.dart';
import '../events/match_paused.dart';
import '../events/move_rejected.dart';
import '../events/state_restored.dart';
import '../i_game_state.dart';
import '../match_timer.dart';
import 'i_match_state.dart';
import 'i_state_transition.dart';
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
  bool start(
    IStateTransition<TCell, TMove, TState> transition,
    MatchTimer? timer,
  ) => _refuse(transition, _reason);

  /// Moves to resolving, which runs the turn.
  @override
  bool play(
    IStateTransition<TCell, TMove, TState> transition,
    MoveCommand<TCell, TMove, TState> command,
    CommandHistory<MoveCommand<TCell, TMove, TState>>? history,
    MatchTimer? timer,
  ) {
    final resolving = ResolvingState<TCell, TMove, TState>();
    transition.changeState(resolving);
    return resolving.resolve(transition, command, history, timer);
  }

  /// Stops the clock and moves to paused.
  @override
  bool pause(
    IStateTransition<TCell, TMove, TState> transition,
    MatchTimer? timer,
  ) {
    timer?.pause();
    transition.changeState(PausedState<TCell, TMove, TState>(), const [
      MatchPaused(),
    ]);
    return true;
  }

  @override
  bool resume(
    IStateTransition<TCell, TMove, TState> transition,
    MatchTimer? timer,
  ) => _refuse(transition, _reason);

  /// Takes the last move back and keeps playing.
  @override
  bool undo(
    IStateTransition<TCell, TMove, TState> transition,
    CommandHistory<MoveCommand<TCell, TMove, TState>>? history,
    MatchTimer? timer,
  ) {
    if (!(history?.undo() ?? false)) {
      return _refuse(transition, 'there is nothing to undo');
    }
    transition.changeState(this, const [StateRestored(wasUndo: true)]);
    return true;
  }

  /// Moves to resolving, which plays the taken-back move again.
  @override
  bool redo(
    IStateTransition<TCell, TMove, TState> transition,
    CommandHistory<MoveCommand<TCell, TMove, TState>>? history,
    MatchTimer? timer,
  ) {
    if (history == null || !history.canRedo) {
      return _refuse(transition, 'there is nothing to redo');
    }
    final resolving = ResolvingState<TCell, TMove, TState>();
    transition.changeState(resolving);
    return resolving.replay(transition, history, timer);
  }

  @override
  bool canUndo(CommandHistory<MoveCommand<TCell, TMove, TState>>? history) =>
      history?.canUndo ?? false;

  @override
  bool canRedo(CommandHistory<MoveCommand<TCell, TMove, TState>>? history) =>
      history?.canRedo ?? false;

  bool _refuse(
    IStateTransition<TCell, TMove, TState> transition,
    String reason,
  ) {
    transition.changeState(this, [MoveRejected(reason)]);
    return false;
  }
}
