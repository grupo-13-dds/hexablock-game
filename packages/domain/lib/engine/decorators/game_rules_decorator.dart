import '../../contracts/i_clonable.dart';
import '../i_game_rules.dart';
import '../i_game_state.dart';
import '../outcome.dart';
import '../turn_result.dart';
import '../validation.dart';

/// Wraps game rules to add one behavior, forwarding everything else.
///
/// Decorator pattern: the base decorator. It implements [IGameRules] and holds
/// another one, so decorators stack on any variant. Subclasses override only the
/// calls they change (D-33).
abstract base class GameRulesDecorator<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IGameRules<TCell, TMove, TState> {
  /// Wraps [inner].
  GameRulesDecorator(this.inner);

  /// The rules this decorator wraps.
  final IGameRules<TCell, TMove, TState> inner;

  @override
  Validation validate(TState state, TMove move) => inner.validate(state, move);

  @override
  TurnResult<TState> takeTurn(TState state, TMove move) =>
      inner.takeTurn(state, move);

  @override
  Outcome evaluate(TState state) => inner.evaluate(state);
}
