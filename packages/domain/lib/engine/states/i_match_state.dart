import '../../contracts/i_clonable.dart';
import '../commands/i_command_history.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import '../action_result.dart';
import 'match_phase.dart';

/// One phase of a match, deciding what every request means in it.
///
/// State pattern: the state. The session (the context, `GameSession` or
/// `UndoableGameSession`) has one method per request it accepts and sends
/// each to the method of the same name of its current state, together with
/// itself as the [IMatchContext]. A state does the work of the requests its
/// phase accepts and changes the context directly with `transitionTo`; it
/// refuses every other one with
/// `ctx.reject('<phase>: <request> not allowed')`.
///
/// The set of requests is closed on purpose, like `MatchPhase`: every state
/// answers every request (start, pause, resume, play a move, undo, redo),
/// so a new request is a new method here, and every state that does not
/// answer it fails to compile. No state asks which request it was given.
/// [undo] and [redo] receive the history as a parameter: only
/// `UndoableGameSession` holds one, so only it can send them; a session
/// without undo never calls them.
///
/// A state knows no variant and not even the session: it sees only the
/// context. States are const and have no fields.
abstract interface class IMatchState<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
> {
  /// The phase this state stands for.
  MatchPhase get phase;

  /// Whether the match clock runs in this phase. The session resumes the
  /// clock on entering a state where it runs and pauses it otherwise, so it
  /// never decides by phase.
  bool get clockRuns;

  /// Starts the match.
  ActionResult start(IMatchContext<TCell, TMove, TState> ctx);

  /// Pauses the match and its clock.
  ActionResult pause(IMatchContext<TCell, TMove, TState> ctx);

  /// Resumes a paused match.
  ActionResult resume(IMatchContext<TCell, TMove, TState> ctx);

  /// Plays [move].
  ActionResult play(IMatchContext<TCell, TMove, TState> ctx, TMove move);

  /// Takes the last move back through [history].
  ActionResult undo(
    IMatchContext<TCell, TMove, TState> ctx,
    ICommandHistory history,
  );

  /// Puts the last taken-back move back through [history].
  ActionResult redo(
    IMatchContext<TCell, TMove, TState> ctx,
    ICommandHistory history,
  );
}
