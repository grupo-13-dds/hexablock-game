import '../../contracts/i_clonable.dart';
import '../commands/i_undo_history.dart';
import '../events/match_resumed.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import '../action_result.dart';
import 'i_match_state.dart';
import 'match_phase.dart';
import 'playing_state.dart';

/// The match was won, and the player may keep playing it.
///
/// State pattern: a concrete state, reached through `ContinuableWon`. It is
/// a victory like `VictoryState` (same phase, clock stopped, no move, undo
/// or redo), but a resume goes back to [PlayingState] with the same board,
/// so the match goes on after the win (Merge: MRG-08). Every other request
/// is refused. A new game is still a new session.
final class ContinuableVictoryState<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IMatchState<TCell, TMove, TState> {
  /// Creates the state.
  const ContinuableVictoryState();

  @override
  MatchPhase get phase => MatchPhase.victory;

  @override
  bool get clockRuns => false;

  @override
  ActionResult resume(IMatchContext<TCell, TMove, TState> ctx) =>
      ctx.transitionTo(
        PlayingState<TCell, TMove, TState>(),
        events: const [MatchResumed()],
      );

  @override
  ActionResult start(IMatchContext<TCell, TMove, TState> ctx) =>
      ctx.reject('${phase.name}: start not allowed');

  @override
  ActionResult pause(IMatchContext<TCell, TMove, TState> ctx) =>
      ctx.reject('${phase.name}: pause not allowed');

  @override
  ActionResult play(IMatchContext<TCell, TMove, TState> ctx, TMove move) =>
      ctx.reject('${phase.name}: play not allowed');

  @override
  ActionResult undo(
    IMatchContext<TCell, TMove, TState> ctx,
    IUndoHistory history,
  ) => ctx.reject('${phase.name}: undo not allowed');

  @override
  ActionResult redo(
    IMatchContext<TCell, TMove, TState> ctx,
    IUndoHistory history,
  ) => ctx.reject('${phase.name}: redo not allowed');
}
