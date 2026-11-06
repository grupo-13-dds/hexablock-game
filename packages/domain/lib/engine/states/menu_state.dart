import '../../contracts/i_clonable.dart';
import '../commands/command_history.dart';
import '../commands/move_command.dart';
import '../events/match_started.dart';
import '../events/move_rejected.dart';
import '../i_game_state.dart';
import '../match_timer.dart';
import 'i_match_state.dart';
import 'i_state_transition.dart';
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
  bool start(
    IStateTransition<TCell, TMove, TState> transition,
    MatchTimer? timer,
  ) {
    timer?.start();
    transition.changeState(PlayingState<TCell, TMove, TState>(), const [
      MatchStarted(),
    ]);
    return true;
  }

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

  @override
  bool resume(
    IStateTransition<TCell, TMove, TState> transition,
    MatchTimer? timer,
  ) => _refuse(transition);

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
