import '../../contracts/i_clonable.dart';
import '../events/match_started.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import 'action_result.dart';
import 'match_actions.dart';
import 'i_match_state.dart';
import 'match_phase.dart';
import 'playing_state.dart';

/// The match has not started; it can only be started.
///
/// State pattern: a concrete state. A start moves to [PlayingState] (the
/// engine starts the clock as it enters playing); every other action is
/// refused.
final class MenuState<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IMatchState<TCell, TMove, TState> {
  /// Creates the state.
  const MenuState();

  @override
  MatchPhase get phase => MatchPhase.menu;

  @override
  bool get clockRuns => false;

  @override
  ActionResult handle(
    IMatchContext<TCell, TMove, TState> ctx,
    IMatchAction<TMove> action,
  ) => switch (action) {
    StartMatch() => ctx.transitionTo(
      PlayingState<TCell, TMove, TState>(),
      events: const [MatchStarted()],
    ),
    _ => ctx.reject('${phase.name}: $action not allowed'),
  };
}
