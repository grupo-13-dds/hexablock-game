import '../../contracts/i_clonable.dart';
import '../events/match_paused.dart';
import '../events/move_rejected.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import 'action_result.dart';
import 'i_match_state.dart';
import 'match_action.dart';
import 'paused_state.dart';
import 'resolving_state.dart';
import 'transition.dart';

/// The match is running and waits for the next move.
///
/// State pattern: a concrete state. A valid play, and an undo or a redo the
/// history can do, are handed over to [ResolvingState], which changes the
/// board and picks the next phase. A play the rules refuse is refused here,
/// with their reason, and changes nothing; so is an undo or a redo with no
/// history or nothing to take back or put back. A pause stops the clock and
/// moves to [PausedState].
final class PlayingState<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IMatchState<TCell, TMove, TState> {
  /// Creates the state.
  const PlayingState();

  @override
  String get name => 'playing';

  @override
  Transition<TCell, TMove, TState> handle(
    IMatchContext<TCell, TMove, TState> ctx,
    MatchAction<TMove> action,
  ) {
    final history = ctx.history;
    switch (action) {
      case PlayMove(:final move):
        // Only a valid move is handed over: an invalid one is refused here,
        // with the rules' reason, before any snapshot is taken.
        final reason = ctx.rules.validate(ctx.state, move).reason;
        if (reason != null) {
          return Transition(
            events: [MoveRejected(reason)],
            result: ActionResult.rejected(reason),
          );
        }
        return Transition.handOver(ResolvingState<TCell, TMove, TState>());
      case PauseMatch():
        ctx.timer.pause();
        return Transition(
          next: PausedState<TCell, TMove, TState>(),
          events: const [MatchPaused()],
        );
      case UndoMove() when history != null:
        if (!history.canUndo) {
          return const Transition(
            events: [MoveRejected('there is nothing to undo')],
            result: ActionResult.rejected('there is nothing to undo'),
          );
        }
        return Transition.handOver(ResolvingState<TCell, TMove, TState>());
      case RedoMove() when history != null:
        if (!history.canRedo) {
          return const Transition(
            events: [MoveRejected('there is nothing to redo')],
            result: ActionResult.rejected('there is nothing to redo'),
          );
        }
        return Transition.handOver(ResolvingState<TCell, TMove, TState>());
      case StartMatch() || ResumeMatch() || UndoMove() || RedoMove():
        return Transition.refused(name, action);
    }
  }

  /// A play or a pause always (a play is validated when it is handled); an
  /// undo or a redo when the history can do it.
  @override
  bool allows(
    IMatchContext<TCell, TMove, TState> ctx,
    MatchAction<TMove> action,
  ) => switch (action) {
    PlayMove() || PauseMatch() => true,
    UndoMove() => ctx.history?.canUndo ?? false,
    RedoMove() => ctx.history?.canRedo ?? false,
    StartMatch() || ResumeMatch() => false,
  };
}
