import '../../contracts/i_clonable.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import 'action_result.dart';
import 'match_actions.dart';
import 'match_phase.dart';

/// One phase of a match, deciding what every action means in it.
///
/// State pattern: the state. The engine (the context) passes each action to
/// its current state together with itself as the [IMatchContext]. The state
/// switches on the actions it accepts, does their work and changes the
/// context directly with `transitionTo`; every other action ends in the
/// switch's default branch, `ctx.reject('<phase>: <action> not allowed')`.
/// Which actions a state accepts is written only there.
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

  /// Decides what [action] does in this phase, and gives back whether it was
  /// accepted.
  ActionResult handle(
    IMatchContext<TCell, TMove, TState> ctx,
    IMatchAction<TMove> action,
  );
}
