import '../contracts/i_clonable.dart';
import 'action_result.dart';
import 'events/i_match_event.dart';
import 'i_game_state.dart';
import 'i_match_context.dart';

/// How a match stands after a turn, and where it goes from there.
///
/// The rules answer it (`IGameRules.evaluate`) and `ResolvingState` hands the
/// match to it: [leave] makes the phase that follows current. Each outcome
/// knows its own next phase (`StillPlaying` goes back to playing, `Won` to
/// victory, `Lost` to game over), so `ResolvingState` has no switch over
/// outcomes, and a new way for a match to end (a draw, or "level cleared, go
/// on to the next one") is a new class with its own match state; no engine
/// file changes (Open/Closed). State pattern: the outcomes choose the
/// transition out of resolving.
///
/// The outcome is asked for only after a play, an undo or a redo. A match
/// therefore cannot end by itself, for example when a time limit runs out
/// with no move made: that needs a new request on `IMatchState` (a tick),
/// which every match state then answers.
abstract interface class IOutcome {
  /// Leaves the resolving phase for the one this outcome leads to, through
  /// [ctx]: announces [events] (an undo's or a redo's `StateRestored`, or
  /// none after a move, whose own events the session has announced already)
  /// and its own ending event, if any, and gives back the accepted result.
  ActionResult leave<
    TCell extends IClonable<TCell>,
    TMove extends Object,
    TState extends IGameState<TCell, TState>
  >(IMatchContext<TCell, TMove, TState> ctx, List<IMatchEvent> events);
}
