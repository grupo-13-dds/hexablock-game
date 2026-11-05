import '../capabilities/i_timed.dart';
import '../contracts/i_clock.dart';

/// Measures the playing time of a match, leaving out the time spent paused.
final class MatchTimer implements ITimed {
  /// Creates a stopped timer that reads time from [clock].
  MatchTimer(this._clock);

  final IClock _clock;
  Duration _accumulated = Duration.zero;
  Duration? _runningSince;

  /// Whether the timer is counting.
  bool get isRunning => _runningSince != null;

  /// Starts counting from zero.
  void start() {
    _accumulated = Duration.zero;
    _runningSince = _clock.now();
  }

  /// Stops counting; the time so far is kept.
  void pause() {
    final since = _runningSince;
    if (since == null) return;
    _accumulated += _clock.now() - since;
    _runningSince = null;
  }

  /// Continues counting after a pause.
  void resume() {
    _runningSince ??= _clock.now();
  }

  @override
  Duration get elapsed {
    final since = _runningSince;
    return since == null ? _accumulated : _accumulated + (_clock.now() - since);
  }
}
