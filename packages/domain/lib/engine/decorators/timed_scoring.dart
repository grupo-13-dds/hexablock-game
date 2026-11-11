import '../../capabilities/i_timed.dart';
import '../events/i_domain_event.dart';
import 'scoring_policy_decorator.dart';

/// Changes the points of a turn according to how long the match has been
/// played.
///
/// Decorator pattern: a concrete decorator. It reads the playing time through
/// [ITimed] (paused time is not counted) when a turn is scored, and only
/// changes the points: it never refuses a move. Fit uses it to take the stars
/// lost to time, so time is counted here and nowhere else.
final class TimedScoring<TState> extends ScoringPolicyDecorator<TState> {
  /// Wraps [inner]; each turn's points become `adjust(points, elapsed)`, with
  /// the playing time read from [_time].
  TimedScoring(super.inner, this._time, {required this.adjust});

  final ITimed _time;

  /// Returns a turn's points given the inner policy's points and the playing
  /// time.
  final int Function(int points, Duration elapsed) adjust;

  @override
  int pointsFor(TState before, TState after, List<IDomainEvent> events) =>
      adjust(super.pointsFor(before, after, events), _time.elapsed);
}
