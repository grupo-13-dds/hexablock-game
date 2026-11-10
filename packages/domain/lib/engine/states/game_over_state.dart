import '../../contracts/i_clonable.dart';
import '../commands/i_command_history.dart';
import '../commands/move_command.dart';
import '../events/match_won.dart';
import '../events/move_rejected.dart';
import '../events/state_restored.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import '../match_timer.dart';
import '../outcome.dart';
import 'i_match_state.dart';
import 'i_state_transition.dart';
import 'playing_state.dart';
import 'victory_state.dart';

/// The match was lost. Only undo and redo are allowed: an undo makes it
/// playable again.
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
  bool start(
    IStateTransition<TCell, TMove, TState> transition,
    MatchTimer? timer,
  ) => _refuse(transition, _reason);

  @override
  bool play(
    IStateTransition<TCell, TMove, TState> transition,
    MoveCommand<TCell, TMove, TState> command,
    ICommandHistory? history,
    MatchTimer? timer,
  ) => _refuse(transition, _reason);

  @override
  bool pause(
    IStateTransition<TCell, TMove, TState> transition,
    MatchTimer? timer,
  ) => _refuse(transition, _reason);

  @override
  bool resume(
    IStateTransition<TCell, TMove, TState> transition,
    MatchTimer? timer,
  ) => _refuse(transition, _reason);

  /// Takes the losing move back and moves to the phase the restored state is
  /// in; back in playing, the clock runs again.
  @override
  bool undo(
    IStateTransition<TCell, TMove, TState> transition,
    IMatchContext<TCell, TMove, TState> ctx,
    MatchTimer? timer,
  ) {
    if (!(ctx.history?.undo() ?? false)) {
      return _refuse(transition, 'there is nothing to undo');
    }
    final outcome = ctx.rules.evaluate(ctx.state);
    if (outcome == Outcome.playing) timer?.resume();
    final score = ctx.state.score;
    transition.changeState(
      switch (outcome) {
        Outcome.playing => PlayingState<TCell, TMove, TState>(),
        Outcome.won => VictoryState<TCell, TMove, TState>(),
        Outcome.lost => this,
      },
      [
        const StateRestored(wasUndo: true),
        if (outcome == Outcome.won) MatchWon(score),
      ],
    );
    return true;
  }

  /// Puts a taken-back move back and moves to the phase the restored state
  /// is in; back in playing, the clock runs again.
  @override
  bool redo(
    IStateTransition<TCell, TMove, TState> transition,
    IMatchContext<TCell, TMove, TState> ctx,
    MatchTimer? timer,
  ) {
    if (!(ctx.history?.redo() ?? false)) {
      return _refuse(transition, 'there is nothing to redo');
    }
    final outcome = ctx.rules.evaluate(ctx.state);
    if (outcome == Outcome.playing) timer?.resume();
    final score = ctx.state.score;
    transition.changeState(
      switch (outcome) {
        Outcome.playing => PlayingState<TCell, TMove, TState>(),
        Outcome.won => VictoryState<TCell, TMove, TState>(),
        Outcome.lost => this,
      },
      [
        const StateRestored(wasUndo: false),
        if (outcome == Outcome.won) MatchWon(score),
      ],
    );
    return true;
  }

  @override
  bool canUndo(ICommandHistory? history) => history?.canUndo ?? false;

  @override
  bool canRedo(ICommandHistory? history) => history?.canRedo ?? false;

  bool _refuse(
    IStateTransition<TCell, TMove, TState> transition,
    String reason,
  ) {
    transition.changeState(this, [MoveRejected(reason)]);
    return false;
  }
}
