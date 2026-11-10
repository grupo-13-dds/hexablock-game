import '../contracts/i_clock.dart';
import 'i_match_timer.dart';

/// Measures the playing time of a match, leaving out the time spent paused.
///
/// [pause] and [resume] can be called twice in a row: the second call
/// changes nothing, so the clock moves only when the phase does.
final class MatchTimer implements IMatchTimer {
  /// Creates a stopped timer that reads time from [clock].
  MatchTimer(this._clock);

  final IClock _clock;
  Duration _accumulated = Duration.zero;
  Duration? _runningSince;

  @override
  void start() {
    _accumulated = Duration.zero;
    _runningSince = _clock.now();
  }

  @override
  void pause() {
    final since = _runningSince;
    if (since == null) return;
    _accumulated += _clock.now() - since;
    _runningSince = null;
  }

  @override
  void resume() {
    _runningSince ??= _clock.now();
  }

  @override
  Duration get elapsed {
    final since = _runningSince;
    return since == null ? _accumulated : _accumulated + (_clock.now() - since);
  }
}
