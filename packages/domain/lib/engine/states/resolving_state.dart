import '../../contracts/i_clonable.dart';
import '../commands/command_history.dart';
import '../commands/move_command.dart';
import '../events/match_lost.dart';
import '../events/match_won.dart';
import '../events/move_rejected.dart';
import '../events/state_restored.dart';
import '../game_engine.dart';
import '../i_game_state.dart';
import '../match_timer.dart';
import '../outcome.dart';
import '../turn_result.dart';
import 'game_over_state.dart';
import 'i_match_state.dart';
import 'playing_state.dart';
import 'victory_state.dart';

/// A turn is being resolved; every other request is refused meanwhile.
///
/// State pattern: a concrete state. [PlayingState] moves the match here and
/// then asks it to [resolve] a move or [replay] a taken-back one. The turn's
/// events are announced while the match is still resolving, so a listener
/// that animates them knows the turn is not over and a request it makes is
/// refused. Then the state moves the match to the phase the outcome calls
/// for. If the rules throw, the match goes back to playing and the error
/// reaches the caller.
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

  /// Runs [command], recording it in [history] if any, and lands the turn.
  bool resolve(
    GameEngine<TCell, TMove, TState> engine,
    MoveCommand<TCell, TMove, TState> command,
    CommandHistory? history,
  ) {
    try {
      if (history != null) {
        history.run(command);
      } else {
        command.execute();
      }
    } catch (_) {
      engine.changeState(PlayingState<TCell, TMove, TState>());
      rethrow;
    }
    return _land(engine, command.result!, restored: false);
  }

  /// Runs the last taken-back command of [history] again and lands the turn.
  bool replay(GameEngine<TCell, TMove, TState> engine, CommandHistory history) {
    final MoveCommand<TCell, TMove, TState> command;
    try {
      final redone = history.redo();
      if (redone is! MoveCommand<TCell, TMove, TState>) {
        throw StateError('The history holds no move to redo.');
      }
      command = redone;
    } catch (_) {
      engine.changeState(PlayingState<TCell, TMove, TState>());
      rethrow;
    }
    final result = command.result!;
    return _land(engine, result, restored: result.accepted);
  }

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

  /// Announces the turn while still resolving, then moves to the phase its
  /// outcome calls for and announces how the match ended, if it did.
  bool _land(
    GameEngine<TCell, TMove, TState> engine,
    TurnResult<TState> result, {
    required bool restored,
  }) {
    final rejection = result.rejection;
    final score = engine.state.score;
    engine.changeState(
      switch (result.outcome) {
        Outcome.playing => PlayingState<TCell, TMove, TState>(),
        Outcome.won => VictoryState<TCell, TMove, TState>(),
        Outcome.lost => GameOverState<TCell, TMove, TState>(),
      },
      before: [
        if (rejection != null) MoveRejected(rejection),
        ...result.events,
      ],
      after: [
        if (restored) const StateRestored(wasUndo: false),
        if (result.outcome == Outcome.won) MatchWon(score),
        if (result.outcome == Outcome.lost) MatchLost(score),
      ],
    );
    return result.accepted;
  }

  bool _refuse(GameEngine<TCell, TMove, TState> engine) {
    engine.changeState(this, before: const [MoveRejected(_reason)]);
    return false;
  }
}
