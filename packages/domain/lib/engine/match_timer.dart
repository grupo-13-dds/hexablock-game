import '../contracts/i_clock.dart';
import 'i_match_timer.dart';

/// Measures the playing time of a match, leaving out the time spent paused.
///
/// The session holds it as an [IMatchTimer] and is the only one that runs or
/// stops it, as each match state's `clockRuns` says; everyone else reads the
/// time through `ITimed`. [pause] and [resume] can be called twice in a row:
/// the second call changes nothing, so the clock moves only when the phase
/// does. Undo and redo never rewind it (FIT-11).
final class MatchTimer implements IMatchTimer {
  /// Creates a stopped timer that reads time from [clock].
  MatchTimer(this._clock);

  final IClock _clock;
  Duration _accumulated = Duration.zero;
  Duration? _runningSince;

  /// Stops counting; the time so far is kept. No effect when the clock is
  /// already stopped.
  @override
  void pause() {
    final since = _runningSince;
    if (since == null) return;
    _accumulated += _clock.now() - since;
    _runningSince = null;
  }

  /// Counts on from the time so far; on a clock that has never run, this
  /// starts it from zero. No effect when the clock is already running.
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
