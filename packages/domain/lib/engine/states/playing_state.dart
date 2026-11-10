import '../../contracts/i_clonable.dart';
import '../events/match_paused.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import 'action_result.dart';
import 'i_match_action.dart';
import 'i_match_state.dart';
import 'match_phase.dart';
import 'pause_match.dart';
import 'paused_state.dart';
import 'play_move.dart';
import 'redo_move.dart';
import 'resolving_state.dart';
import 'undo_move.dart';

/// The match is running and waits for the next move.
///
/// State pattern: a concrete state. A play is resolved by [ResolvingState],
/// which runs it through the rules once, changes the board and picks the
/// next phase; so are an undo and a redo when the history can do them. When
/// it cannot (always, for a `NoHistory`), they are refused here. A pause
/// moves to [PausedState] (the engine stops the clock as it enters paused).
final class PlayingState<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IMatchState<TCell, TMove, TState> {
  /// Creates the state.
  const PlayingState();

  @override
  MatchPhase get phase => MatchPhase.playing;

  @override
  ActionResult handle(
    IMatchContext<TCell, TMove, TState> ctx,
    IMatchAction<TMove> action,
  ) => switch (action) {
    PlayMove<TMove>(:final move) =>
      ResolvingState<TCell, TMove, TState>().resolvePlay(ctx, move),
    UndoMove() when ctx.history.canUndo =>
      ResolvingState<TCell, TMove, TState>().resolveUndo(ctx),
    UndoMove() => ctx.reject('there is nothing to undo'),
    RedoMove() when ctx.history.canRedo =>
      ResolvingState<TCell, TMove, TState>().resolveRedo(ctx),
    RedoMove() => ctx.reject('there is nothing to redo'),
    PauseMatch() => ctx.transitionTo(
      PausedState<TCell, TMove, TState>(),
      events: const [MatchPaused()],
    ),
    _ => ctx.reject('${phase.name}: $action not allowed'),
  };
}
