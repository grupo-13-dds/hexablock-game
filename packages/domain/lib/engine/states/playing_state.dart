import '../../contracts/i_clonable.dart';
import '../commands/i_command_history.dart';
import '../commands/move_command.dart';
import '../events/match_lost.dart';
import '../events/match_paused.dart';
import '../events/match_won.dart';
import '../events/move_rejected.dart';
import '../events/state_restored.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import '../match_timer.dart';
import '../outcome.dart';
import 'game_over_state.dart';
import 'i_match_state.dart';
import 'i_state_transition.dart';
import 'paused_state.dart';
import 'resolving_state.dart';
import 'victory_state.dart';

/// The match is running and waits for the next move.
///
/// State pattern: a concrete state. A play first moves the match to
/// [ResolvingState], which then runs the turn; a pause stops the clock. An
/// undo or a redo puts a saved point back through the history, without
/// running the rules, then moves the match to the phase the rules evaluate
/// for the restored state; a redo that ends the match stops the clock.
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
    ICommandHistory? history,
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

  /// Takes the last move back and moves to the phase the restored state is
  /// in, normally playing.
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
    if (outcome != Outcome.playing) timer?.pause();
    final score = ctx.state.score;
    transition.changeState(
      switch (outcome) {
        Outcome.playing => this,
        Outcome.won => VictoryState<TCell, TMove, TState>(),
        Outcome.lost => GameOverState<TCell, TMove, TState>(),
      },
      [
        const StateRestored(wasUndo: true),
        if (outcome == Outcome.won) MatchWon(score),
        if (outcome == Outcome.lost) MatchLost(score),
      ],
    );
    return true;
  }

  /// Puts the taken-back move back and moves to the phase the restored state
  /// is in; a redo that ends the match stops the clock.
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
    if (outcome != Outcome.playing) timer?.pause();
    final score = ctx.state.score;
    transition.changeState(
      switch (outcome) {
        Outcome.playing => this,
        Outcome.won => VictoryState<TCell, TMove, TState>(),
        Outcome.lost => GameOverState<TCell, TMove, TState>(),
      },
      [
        const StateRestored(wasUndo: false),
        if (outcome == Outcome.won) MatchWon(score),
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
