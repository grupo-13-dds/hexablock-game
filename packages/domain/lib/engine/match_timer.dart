import '../contracts/i_clock.dart';
import '../shared/optional.dart';
import 'i_match_timer.dart';

/// Measures the playing time of a match, leaving out the time spent paused.
///
/// The session holds it as an [IMatchTimer] and is the only one that runs or
/// stops it, as each match state's `clockRuns` says; everyone else reads the
/// time through `ITimed`. [pause] and [resume] can be called twice in a row:
/// the second call changes nothing, so the clock moves only when the phase
/// does. Undo and redo never rewind it (FIT-11).
final class MatchTimer implements IMatchTimer {
  /// Creates a stopped timer that reads time from [clock], with [elapsed]
  /// already played (a reopened saved match), none by default.
  ///
  /// Throws [ArgumentError] when [elapsed] is negative.
  MatchTimer(this._clock, {Duration elapsed = Duration.zero})
    : _accumulated = elapsed {
    if (elapsed.isNegative) {
      throw ArgumentError.value(elapsed, 'elapsed', 'must not be negative');
    }
  }

  final IClock _clock;
  Duration _accumulated;

  /// When the clock last started running; nothing while it is stopped.
  Optional<Duration> _runningSince = const Optional.none();

  /// Stops counting; the time so far is kept. No effect when the clock is
  /// already stopped.
  @override
  void pause() {
    _runningSince.fold(
      some: (since) {
        _accumulated += _clock.now() - since;
        _runningSince = const Optional.none();
      },
      none: () {},
    );
  }

  /// Counts on from the time so far; on a clock that has never run, this
  /// starts it from zero. No effect when the clock is already running.
  @override
  void resume() {
    _runningSince = _runningSince.fold(
      some: Optional.of,
      none: () => Optional.of(_clock.now()),
    );
  }

  @override
  Duration get elapsed {
    return _runningSince.fold(
      some: (since) => _accumulated + (_clock.now() - since),
      none: () => _accumulated,
    );
  }
}
