import '../../contracts/i_clonable.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import '../action_result.dart';
import 'match_phase.dart';

/// One phase of a match, deciding what every request means in it.
///
/// State pattern: the state. The engine (the context) has one method per
/// request a match accepts (start, pause, resume, play a move, undo, redo)
/// and sends each to the method of the same name of its current state,
/// together with itself as the [IMatchContext]. A state does the work of the
/// requests its phase accepts and changes the context directly with
/// `transitionTo`; it refuses every other one with
/// `ctx.reject('<phase>: <request> not allowed')`.
///
/// The set of requests is closed on purpose, like `MatchPhase`: every state
/// answers every request, so a new request is a new method here, and every
/// state that does not answer it fails to compile. No state asks which
/// request it was given.
///
/// A state knows no variant and not even the engine: it sees only the
/// context. States are const and have no fields.
abstract interface class IMatchState<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
> {
  /// The phase this state stands for.
  MatchPhase get phase;

  /// Whether the match clock runs in this phase. The engine resumes the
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

  /// Takes the last move back.
  ActionResult undo(IMatchContext<TCell, TMove, TState> ctx);

  /// Puts the last taken-back move back.
  ActionResult redo(IMatchContext<TCell, TMove, TState> ctx);
}
