import '../../contracts/i_clonable.dart';
import '../commands/command_history.dart';
import '../commands/move_command.dart';
import '../events/match_resumed.dart';
import '../events/move_rejected.dart';
import '../i_game_state.dart';
import '../match_timer.dart';
import 'i_match_state.dart';
import 'i_state_transition.dart';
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
  bool start(
    IStateTransition<TCell, TMove, TState> transition,
    MatchTimer? timer,
  ) => _refuse(transition);

  @override
  bool play(
    IStateTransition<TCell, TMove, TState> transition,
    MoveCommand<TCell, TMove, TState> command,
    CommandHistory<MoveCommand<TCell, TMove, TState>>? history,
    MatchTimer? timer,
  ) => _refuse(transition);

  @override
  bool pause(
    IStateTransition<TCell, TMove, TState> transition,
    MatchTimer? timer,
  ) => _refuse(transition);

  /// Restarts the clock and moves back to playing.
  @override
  bool resume(
    IStateTransition<TCell, TMove, TState> transition,
    MatchTimer? timer,
  ) {
    timer?.resume();
    transition.changeState(PlayingState<TCell, TMove, TState>(), const [
      MatchResumed(),
    ]);
    return true;
  }

  @override
  bool undo(
    IStateTransition<TCell, TMove, TState> transition,
    CommandHistory<MoveCommand<TCell, TMove, TState>>? history,
    MatchTimer? timer,
  ) => _refuse(transition);

  @override
  bool redo(
    IStateTransition<TCell, TMove, TState> transition,
    CommandHistory<MoveCommand<TCell, TMove, TState>>? history,
    MatchTimer? timer,
  ) => _refuse(transition);

  @override
  bool canUndo(CommandHistory<MoveCommand<TCell, TMove, TState>>? history) =>
      false;

  @override
  bool canRedo(CommandHistory<MoveCommand<TCell, TMove, TState>>? history) =>
      false;

  bool _refuse(IStateTransition<TCell, TMove, TState> transition) {
    transition.changeState(this, const [MoveRejected(_reason)]);
    return false;
  }
}
