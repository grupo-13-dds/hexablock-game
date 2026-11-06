import '../../contracts/i_clonable.dart';
import '../commands/command_history.dart';
import '../commands/move_command.dart';
import '../events/match_lost.dart';
import '../events/match_won.dart';
import '../events/move_rejected.dart';
import '../events/points_scored.dart';
import '../events/state_restored.dart';
import '../i_game_state.dart';
import '../match_timer.dart';
import '../outcome.dart';
import '../turn_result.dart';
import 'game_over_state.dart';
import 'i_match_state.dart';
import 'i_state_transition.dart';
import 'playing_state.dart';
import 'victory_state.dart';

/// A turn is being resolved; every other request is refused meanwhile.
///
/// State pattern: a concrete state. [PlayingState] moves the match here and
/// then asks it to [resolve] a move or [replay] a taken-back one. The turn's
/// events are announced while the match is still resolving, so a listener
/// that animates them knows the turn is not over and a request it makes is
/// refused. Then the state moves the match to the phase the outcome calls
/// for, stopping the timer when the match ends. If the rules throw, the match
/// goes back to playing and the error reaches the caller.
final class ResolvingState<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IMatchState<TCell, TMove, TState> {
  /// Creates the state.
  const ResolvingState();

  static const String _reason = 'a turn is being resolved';

  @override
  String get name => 'resolving';

  /// Runs [command], recording it in [history] if any, and lands the turn;
  /// [timer] is stopped if the turn ends the match.
  bool resolve(
    IStateTransition<TCell, TMove, TState> transition,
    MoveCommand<TCell, TMove, TState> command,
    CommandHistory<MoveCommand<TCell, TMove, TState>>? history,
    MatchTimer? timer,
  ) => _runTurn(
    transition,
    () {
      if (history != null) {
        history.run(command);
      } else {
        command.execute();
      }
      return command;
    },
    timer,
    isRedo: false,
  );

  /// Runs the last taken-back command of [history] again and lands the turn.
  bool replay(
    IStateTransition<TCell, TMove, TState> transition,
    CommandHistory<MoveCommand<TCell, TMove, TState>> history,
    MatchTimer? timer,
  ) => _runTurn(
    transition,
    () => history.redo() ?? (throw StateError('There is no move to redo.')),
    timer,
    isRedo: true,
  );

  /// The steps every turn shares: [run] executes the move and returns the
  /// command it ran; if it throws, the match goes back to playing and the
  /// error reaches the caller. Otherwise the turn lands, and a redo that took
  /// effect also announces `StateRestored`.
  bool _runTurn(
    IStateTransition<TCell, TMove, TState> transition,
    MoveCommand<TCell, TMove, TState> Function() run,
    MatchTimer? timer, {
    required bool isRedo,
  }) {
    final MoveCommand<TCell, TMove, TState> command;
    try {
      command = run();
    } catch (_) {
      transition.changeState(PlayingState<TCell, TMove, TState>());
      rethrow;
    }
    final result = command.result!;
    return _land(
      transition,
      result,
      command.outcome!,
      timer,
      restored: isRedo && result.accepted,
    );
  }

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

  /// Announces the turn in this phase, with the points it earned, then moves
  /// to the phase its [outcome] calls for and announces there how the match
  /// ended, if it did.
  bool _land(
    IStateTransition<TCell, TMove, TState> transition,
    TurnResult<TState> result,
    Outcome outcome,
    MatchTimer? timer, {
    required bool restored,
  }) {
    final rejection = result.rejection;
    final score = result.state.score;
    transition.changeState(this, [
      if (rejection != null) MoveRejected(rejection),
      ...result.events,
      if (result.accepted && result.points != 0)
        PointsScored(result.points, score),
    ]);
    // The match ends on a win or a loss: its time stops there.
    if (outcome != Outcome.playing) timer?.pause();
    transition.changeState(
      switch (outcome) {
        Outcome.playing => PlayingState<TCell, TMove, TState>(),
        Outcome.won => VictoryState<TCell, TMove, TState>(),
        Outcome.lost => GameOverState<TCell, TMove, TState>(),
      },
      [
        if (restored) const StateRestored(wasUndo: false),
        if (outcome == Outcome.won) MatchWon(score),
        if (outcome == Outcome.lost) MatchLost(score),
      ],
    );
    return result.accepted;
  }

  bool _refuse(IStateTransition<TCell, TMove, TState> transition) {
    transition.changeState(this, const [MoveRejected(_reason)]);
    return false;
  }
}
