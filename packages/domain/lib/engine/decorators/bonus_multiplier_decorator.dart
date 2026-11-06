import '../../contracts/i_clonable.dart';
import '../i_game_state.dart';
import '../turn_result.dart';
import 'game_rules_decorator.dart';

/// Multiplies the points of a turn when a condition on its result holds.
///
/// Decorator pattern: a concrete decorator. A combo bonus is one use: the
/// condition looks at the events of the turn. It only returns a result with
/// more points; the move command adds the final points to the score.
final class BonusMultiplierDecorator<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    extends GameRulesDecorator<TCell, TMove, TState> {
  /// Wraps [inner]; when an accepted turn satisfies [when], its points are
  /// multiplied by [factor] (at least 1).
  BonusMultiplierDecorator(
    super.inner, {
    required this.factor,
    required this.when,
  }) {
    if (factor < 1) {
      throw ArgumentError.value(factor, 'factor', 'must be at least 1');
    }
  }

  /// The multiplier applied to the points of a qualifying turn.
  final int factor;

  /// Decides, from the inner result, whether the bonus applies.
  final bool Function(TurnResult<TState> result) when;

  @override
  TurnResult<TState> takeTurn(TState state, TMove move) {
    final result = super.takeTurn(state, move);
    if (!result.accepted || !when(result)) return result;
    return TurnResult<TState>(
      state: result.state,
      events: result.events,
      points: result.points * factor,
    );
  }
}
