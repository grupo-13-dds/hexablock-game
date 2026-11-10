import '../../contracts/i_clonable.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import 'match_action.dart';
import 'match_phase.dart';
import 'transition.dart';

/// One phase of a match, deciding what every action means in it.
///
/// State pattern: the state. The engine (the context) passes each action to
/// its current state together with itself as the [IMatchContext]. The state
/// does the work it allows (drives the timer, runs a move, walks the history)
/// and returns a [Transition] that says which phase comes next, what to
/// announce and what to give back; it never changes the context's phase
/// itself, and never announces `MatchStateChanged`. Each state switches on
/// the action and handles only what it supports; everything else is refused
/// with `Transition.refused`.
///
/// A state knows no variant and not even the engine: it sees only the
/// context.
abstract interface class IMatchState<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
> {
  /// The phase this state stands for.
  MatchPhase get phase;

  /// Decides what [action] does in this phase.
  Transition<TCell, TMove, TState> handle(
    IMatchContext<TCell, TMove, TState> ctx,
    MatchAction<TMove> action,
  );

  /// Whether a request for [action] would be accepted or handed over now.
  bool allows(
    IMatchContext<TCell, TMove, TState> ctx,
    MatchAction<TMove> action,
  );
}
