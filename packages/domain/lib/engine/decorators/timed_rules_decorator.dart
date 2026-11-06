import '../../capabilities/i_timed.dart';
import '../../contracts/i_clonable.dart';
import '../i_game_state.dart';
import '../turn_result.dart';
import 'game_rules_decorator.dart';

/// Changes the points of a turn according to how long the match has been
/// played.
///
/// Decorator pattern: a concrete decorator. It reads the playing time through
/// [ITimed] (paused time is not counted) and never refuses a move: time only
/// changes the points. Fit uses it to take stars away from a slow win. Like
/// every decorator, it only returns a result with other points; the move
/// command adds the final points to the score.
final class TimedRulesDecorator<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    extends GameRulesDecorator<TCell, TMove, TState> {
  /// Wraps [inner]; each accepted turn's points become
  /// `adjust(points, elapsed)`, with the playing time read from [timer].
  TimedRulesDecorator(super.inner, this._timer, {required this.adjust});

  final ITimed _timer;

  /// Returns a turn's points given its points so far and the playing time.
  final int Function(int points, Duration elapsed) adjust;

  @override
  TurnResult<TState> takeTurn(TState state, TMove move) {
    final result = super.takeTurn(state, move);
    if (!result.accepted) return result;
    return TurnResult<TState>(
      state: result.state,
      events: result.events,
      points: adjust(result.points, _timer.elapsed),
    );
  }
}
