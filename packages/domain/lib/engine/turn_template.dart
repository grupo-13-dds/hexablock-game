import '../contracts/i_clonable.dart';
import 'events/i_domain_event.dart';
import 'events/move_rejected.dart';
import 'i_game_rules.dart';
import 'i_game_state.dart';
import 'outcome.dart';
import 'turn_result.dart';
import 'validation.dart';

/// The fixed order of a turn; each variant fills in its steps.
///
/// Template Method pattern: the template. [takeTurn] runs validate, clone the
/// state, [apply], [resolve], [score] and [evaluate], in that order.
/// Subclasses implement [validate], [apply] and [evaluate], may override
/// [resolve] and [score], and must not override [takeTurn]: the order is the
/// contract. Dart has no annotation for this without a package, so it is
/// documented instead (D-35).
abstract base class TurnTemplate<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IGameRules<TCell, TMove, TState> {
  @override
  TurnResult<TState> takeTurn(TState state, TMove move) {
    final validation = validate(state, move);
    if (!validation.isAccepted) {
      final reason = validation.reason ?? 'move rejected';
      return TurnResult<TState>(
        state: state,
        events: [MoveRejected(reason)],
        outcome: evaluate(state),
        accepted: false,
        rejection: reason,
      );
    }
    final next = state.clone();
    final events = <IDomainEvent>[];
    apply(next, move, events);
    resolve(next, events);
    final points = score(state, next, events);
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

  /// The points earned by the turn. Returns 0 by default; variants override it
  /// to delegate to their scoring policy.
  int score(TState before, TState after, List<IDomainEvent> events) => 0;
}
