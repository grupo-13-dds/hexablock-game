import '../contracts/i_clonable.dart';
import '../shared/i_scoring_policy.dart';
import 'action_result.dart';
import 'events/i_domain_event.dart';
import 'game_result.dart';
import 'i_game_rules.dart';
import 'i_game_state.dart';
import 'i_outcome.dart';
import 'turn_result.dart';

/// The fixed order of a turn; each variant fills in its steps.
///
/// Template Method pattern: the template. [takeTurn] runs validate, clone
/// the state, [apply], [resolve], score, add the points to the score,
/// [replenish] and [evaluate], in that order: the same flow for every
/// variant. The score step asks the scoring policy given to the constructor;
/// its points are final, because any decorator wraps the policy itself, so
/// the template adds them to the score once. Scoring sees the turn before
/// anything new is dealt, and [evaluate] sees the state after it. No variant
/// scores on its own: subclasses implement [validate], [apply] and
/// [evaluate], may override [resolve] and [replenish], and must not override
/// [takeTurn]: the order is the contract. Dart has no annotation for this
/// without a package, so it is documented instead.
///
/// The match validates a move before handing it over (`PlayingState`), and
/// [takeTurn] validates it again, so the rules stay safe for any caller.
/// [validate] has no side effects, so the second call costs only time.
///
/// [TEvent] is the variant's event family: the hooks can add only that
/// family's events, and the turn result carries them typed.
abstract base class TurnTemplate<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>,
  TEvent extends IDomainEvent
>
    implements IGameRules<TCell, TMove, TState, TEvent> {
  /// Creates the template, scoring every accepted turn with [scoring].
  TurnTemplate(IScoringPolicy<TState> scoring) : _scoring = scoring;

  final IScoringPolicy<TState> _scoring;

  @override
  TurnResult<TState, TEvent> takeTurn(TState state, TMove move) {
    final validation = validate(state, move);
    if (!validation.accepted) {
      return TurnResult<TState, TEvent>.rejected(
        validation.reason,
        state: state,
        outcome: evaluate(state),
      );
    }
    final next = state.clone();
    final events = <TEvent>[];
    apply(next, move, events);
    resolve(next, events);
    final points = _scoring.pointsFor(state, next);
    next.addPoints(points);
    replenish(next, events);
    return TurnResult<TState, TEvent>.accepted(
      state: next,
      events: List<TEvent>.unmodifiable(events),
      points: points,
      outcome: evaluate(next),
    );
  }

  @override
  ActionResult validate(TState state, TMove move);

  @override
  IOutcome evaluate(TState state);

  /// The score, whether the match was [won] and the playing time. A variant
  /// with levels or stars overrides it to add them.
  @override
  GameResult conclude(TState state, Duration elapsed, {required bool won}) =>
      GameResult(state.score, won, elapsed);

  /// Applies [move] to [state], which is already a copy, adding what happened
  /// to [events].
  void apply(TState state, TMove move, List<TEvent> events);

  /// Settles what the move caused on the board (clearing lines, for
  /// example). Does nothing by default.
  void resolve(TState state, List<TEvent> events) {}

  /// Deals what comes next from the state's piece source, drawing with the
  /// state's generator: a new tray, a refilled slot or a spawned tile. Does
  /// nothing by default.
  void replenish(TState state, List<TEvent> events) {}
}
