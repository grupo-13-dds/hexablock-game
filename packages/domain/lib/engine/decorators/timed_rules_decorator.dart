import '../../contracts/i_clonable.dart';
import '../../capabilities/i_timed.dart';
import '../events/move_rejected.dart';
import '../i_game_state.dart';
import '../outcome.dart';
import '../turn_result.dart';
import '../validation.dart';
import 'game_rules_decorator.dart';

/// Adds a time limit to any rules.
///
/// Decorator pattern: a concrete decorator. Once the timer reaches the limit,
/// moves are rejected and the match evaluates as lost. It reads only the
/// [ITimed] capability.
final class TimedRulesDecorator<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    extends GameRulesDecorator<TCell, TMove, TState> {
  /// Wraps [inner], limiting play to [limit] as measured by [timer].
  TimedRulesDecorator(super.inner, this._timer, this._limit);

  static const String _reason = 'time is up';

  final ITimed _timer;
  final Duration _limit;

  bool get _timeIsUp => _timer.elapsed >= _limit;

  @override
  Validation validate(TState state, TMove move) => _timeIsUp
      ? const Validation.rejected(_reason)
      : super.validate(state, move);

  @override
  TurnResult<TState> takeTurn(TState state, TMove move) {
    if (_timeIsUp) {
      return TurnResult<TState>(
        state: state,
        events: const [MoveRejected(_reason)],
        outcome: Outcome.lost,
        accepted: false,
        rejection: _reason,
      );
    }
    return super.takeTurn(state, move);
  }

  @override
  Outcome evaluate(TState state) =>
      _timeIsUp ? Outcome.lost : super.evaluate(state);
}
