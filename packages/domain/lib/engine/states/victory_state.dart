import '../../contracts/i_clonable.dart';
import '../commands/i_command_history.dart';
import '../commands/move_command.dart';
import '../events/match_lost.dart';
import '../events/move_rejected.dart';
import '../events/state_restored.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import '../match_timer.dart';
import '../outcome.dart';
import 'game_over_state.dart';
import 'i_match_state.dart';
import 'i_state_transition.dart';
import 'playing_state.dart';

/// The match was won. Only undo and redo are allowed: an undo makes it
/// playable again.
///
/// State pattern: a concrete state.
final class VictoryState<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IMatchState<TCell, TMove, TState> {
  /// Creates the state.
  const VictoryState();

  static const String _reason = 'the match is over';

  @override
  String get name => 'victory';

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

  /// Takes the winning move back and moves to the phase the restored state is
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
        Outcome.won => this,
        Outcome.lost => GameOverState<TCell, TMove, TState>(),
      },
      [
        const StateRestored(wasUndo: true),
        if (outcome == Outcome.lost) MatchLost(score),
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
        Outcome.won => this,
        Outcome.lost => GameOverState<TCell, TMove, TState>(),
      },
      [
        const StateRestored(wasUndo: false),
        if (outcome == Outcome.lost) MatchLost(score),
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
