import '../contracts/i_clonable.dart';
import 'action_result.dart';
import 'events/i_domain_event.dart';
import 'i_game_state.dart';
import 'i_match_context.dart';
import 'i_outcome.dart';
import 'states/playing_state.dart';

/// The match goes on: it leaves resolving for playing.
final class StillPlaying implements IOutcome {
  /// Creates the outcome.
  const StillPlaying();

  @override
  ActionResult leave<
    TCell extends IClonable<TCell>,
    TMove extends Object,
    TState extends IGameState<TCell, TState>
  >(IMatchContext<TCell, TMove, TState> ctx, List<IDomainEvent> events) =>
      ctx.transitionTo(PlayingState<TCell, TMove, TState>(), events: events);
}
