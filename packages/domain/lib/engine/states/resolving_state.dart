import '../../contracts/i_clonable.dart';
import '../commands/move_command.dart';
import '../events/i_domain_event.dart';
import '../events/match_lost.dart';
import '../events/match_won.dart';
import '../events/move_rejected.dart';
import '../events/points_scored.dart';
import '../events/state_restored.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import '../outcome.dart';
import 'action_result.dart';
import 'game_over_state.dart';
import 'i_match_state.dart';
import 'match_action.dart';
import 'playing_state.dart';
import 'transition.dart';
import 'victory_state.dart';

/// A play, an undo or a redo is being resolved: the one place where the
/// board changes.
///
/// State pattern: a concrete state. [PlayingState] hands those three actions
/// over to it, and that is the only way they reach it: the engine refuses any
/// request made while it announces events. [handle] first changes the board
/// in a switch on the action: it runs the move as a [MoveCommand] (through
/// the history when there is one), or takes a move back or puts it back
/// through the history and announces `StateRestored`. Then one shared ending
/// evaluates the state with the rules and picks playing, victory or game
/// over, with the clock running in playing and stopped at a win or a loss.
/// A move the rules refuse here goes back to playing, rejected: [PlayingState]
/// validates first, but the rules' turn may still refuse a move that passed
/// validation, and its outcome is then not evaluated. If the rules throw, the
/// engine puts the match back in the phase it came from. Every other action
/// is refused, and [allows] is always false.
final class ResolvingState<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IMatchState<TCell, TMove, TState> {
  /// Creates the state.
  const ResolvingState();

  @override
  String get name => 'resolving';

  @override
  Transition<TCell, TMove, TState> handle(
    IMatchContext<TCell, TMove, TState> ctx,
    MatchAction<TMove> action,
  ) {
    final List<IDomainEvent> events;
    switch (action) {
      case PlayMove(:final move):
        final command = MoveCommand<TCell, TMove, TState>(ctx, move);
        final history = ctx.history;
        if (history != null) {
          history.run(command);
        } else {
          command.execute();
        }
        final result = command.result!;
        final rejection = result.rejection;
        if (rejection != null) {
          return Transition(
            next: PlayingState<TCell, TMove, TState>(),
            events: [MoveRejected(rejection)],
            result: ActionResult.rejected(rejection),
          );
        }
        events = [
          ...result.events,
          if (result.points != 0)
            PointsScored(result.points, result.state.score),
        ];
      case UndoMove():
        if (!(ctx.history?.undo() ?? false)) {
          return Transition(
            next: PlayingState<TCell, TMove, TState>(),
            events: const [MoveRejected('there is nothing to undo')],
            result: const ActionResult.rejected('there is nothing to undo'),
          );
        }
        events = const [StateRestored(wasUndo: true)];
      case RedoMove():
        if (!(ctx.history?.redo() ?? false)) {
          return Transition(
            next: PlayingState<TCell, TMove, TState>(),
            events: const [MoveRejected('there is nothing to redo')],
            result: const ActionResult.rejected('there is nothing to redo'),
          );
        }
        events = const [StateRestored(wasUndo: false)];
      case StartMatch() || PauseMatch() || ResumeMatch():
        return Transition.refused(name, action);
    }
    // The shared ending: the rules evaluate the changed state, which picks
    // the next phase. The clock runs in playing and stops at the end; both
    // calls do nothing when the clock already is so.
    final outcome = ctx.rules.evaluate(ctx.state);
    final score = ctx.state.score;
    if (outcome == Outcome.playing) {
      ctx.timer.resume();
    } else {
      ctx.timer.pause();
    }
    return Transition(
      next: switch (outcome) {
        Outcome.playing => PlayingState<TCell, TMove, TState>(),
        Outcome.won => VictoryState<TCell, TMove, TState>(),
        Outcome.lost => GameOverState<TCell, TMove, TState>(),
      },
      events: [
        ...events,
        if (outcome == Outcome.won) MatchWon(score),
        if (outcome == Outcome.lost) MatchLost(score),
      ],
    );
  }

  @override
  bool allows(
    IMatchContext<TCell, TMove, TState> ctx,
    MatchAction<TMove> action,
  ) => false;
}
