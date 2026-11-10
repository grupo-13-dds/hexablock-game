import '../contracts/i_clonable.dart';
import '../shared/i_scoring_policy.dart';
import 'events/i_domain_event.dart';
import 'i_game_rules.dart';
import 'i_game_state.dart';
import 'outcome.dart';
import 'turn_result.dart';
import 'validation.dart';

/// The fixed order of a turn; each variant fills in its steps.
///
/// Template Method pattern: the template. [takeTurn] runs validate, clone the
/// state, [apply], [resolve], score, add the points to the score and
/// [evaluate], in that order. The score step asks the scoring policy given
/// to the constructor; its points are final, because any decorator wraps the
/// policy itself, so the template adds them to the score once and then
/// evaluates the final state. No variant scores on its own: subclasses
/// implement [validate], [apply] and [evaluate], may override [resolve], and
/// must not override [takeTurn]: the order is the contract. Dart has no
/// annotation for this without a package, so it is documented instead.
abstract base class TurnTemplate<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IGameRules<TCell, TMove, TState> {
  /// Creates the template, scoring every accepted turn with [scoring].
  TurnTemplate(IScoringPolicy<TState> scoring) : _scoring = scoring;

  final IScoringPolicy<TState> _scoring;

  @override
  TurnResult<TState> takeTurn(TState state, TMove move) {
    final validation = validate(state, move);
    if (!validation.isAccepted) {
      final reason = validation.reason ?? 'move rejected';
      return TurnResult<TState>(
        state: state,
        rejection: reason,
        outcome: evaluate(state),
      );
    }
    final next = state.clone();
    final events = <IDomainEvent>[];
    apply(next, move, events);
    resolve(next, events);
    final points = _scoring.pointsFor(state, next, events);
    next.score += points;
    return TurnResult<TState>(
      state: next,
      events: events,
      points: points,
      outcome: evaluate(next),
    );
  }

  @override
  Validation validate(TState state, TMove move);

  @override
  Outcome evaluate(TState state);

  /// Applies [move] to [state], which is already a copy, adding what happened
  /// to [events].
  void apply(TState state, TMove move, List<IDomainEvent> events);

  /// Settles what the move caused (clearing lines, spawning pieces). Does
  /// nothing by default.
  void resolve(TState state, List<IDomainEvent> events) {}
}
