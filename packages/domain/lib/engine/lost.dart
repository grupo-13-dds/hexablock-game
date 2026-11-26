import '../contracts/i_clonable.dart';
import 'action_result.dart';
import 'events/i_domain_event.dart';
import 'events/match_lost.dart';
import 'i_game_state.dart';
import 'i_match_context.dart';
import 'i_outcome.dart';
import 'states/game_over_state.dart';

/// The player has lost: the match leaves resolving for game over and
/// announces `MatchLost` last, with the result the rules conclude for a lost
/// match. The request that lost gives back that same result
/// (`ActionResult.ended`).
final class Lost implements IOutcome {
  /// Creates the outcome.
  const Lost();

  @override
  ActionResult leave<
    TCell extends IClonable<TCell>,
    TMove extends Object,
    TState extends IGameState<TCell, TState>
  >(IMatchContext<TCell, TMove, TState> ctx, List<IDomainEvent> events) {
    final result = ctx.rules.conclude(ctx.state, ctx.elapsed, won: false);
    final left = ctx.transitionTo(
      GameOverState<TCell, TMove, TState>(),
      events: [...events, MatchLost(result)],
    );
    return left.accepted ? ActionResult.ended(result) : left;
  }
}
