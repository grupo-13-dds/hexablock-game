import '../contracts/i_clonable.dart';
import 'action_result.dart';
import 'events/i_match_event.dart';
import 'events/match_won.dart';
import 'i_game_state.dart';
import 'i_match_context.dart';
import 'i_outcome.dart';
import 'states/continuable_victory_state.dart';

/// The player has won, and may keep playing: the match leaves resolving for
/// a victory the player can go on from (`ContinuableVictoryState`) and
/// announces `MatchWon` last, with the result the rules conclude for a won
/// match. The request that won gives back that same result
/// (`ActionResult.ended`).
///
/// A new class instead of a change to `Won` (Open/Closed, as `IOutcome`
/// plans): a variant whose won match is final, such as Fit, keeps `Won`.
final class ContinuableWon implements IOutcome {
  /// Creates the outcome.
  const ContinuableWon();

  @override
  ActionResult leave<
    TCell extends IClonable<TCell>,
    TMove extends Object,
    TState extends IGameState<TCell, TState>
  >(IMatchContext<TCell, TMove, TState> ctx, List<IMatchEvent> events) {
    final result = ctx.rules.conclude(ctx.state, ctx.elapsed, won: true);
    final left = ctx.transitionTo(
      ContinuableVictoryState<TCell, TMove, TState>(),
      events: [...events, MatchWon(result)],
    );
    return left.accepted ? ActionResult.ended(result) : left;
  }
}
