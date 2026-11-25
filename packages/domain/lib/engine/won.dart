import '../contracts/i_clonable.dart';
import 'action_result.dart';
import 'events/i_domain_event.dart';
import 'events/match_won.dart';
import 'i_game_state.dart';
import 'i_match_context.dart';
import 'i_outcome.dart';
import 'states/victory_state.dart';

/// The player has won: the match leaves resolving for victory and announces
/// `MatchWon` last, with the result the rules conclude for a won match. The
/// request that won gives back that same result (`ActionResult.ended`).
final class Won implements IOutcome {
  /// Creates the outcome.
  const Won();

  @override
  ActionResult leave<
    TCell extends IClonable<TCell>,
    TMove extends Object,
    TState extends IGameState<TCell, TState>
  >(IMatchContext<TCell, TMove, TState> ctx, List<IDomainEvent> events) {
    final result = ctx.rules.conclude(ctx.state, ctx.elapsed, won: true);
    final left = ctx.transitionTo(
      VictoryState<TCell, TMove, TState>(),
      events: [...events, MatchWon(result)],
    );
    return left.accepted ? ActionResult.ended(result) : left;
  }
}
