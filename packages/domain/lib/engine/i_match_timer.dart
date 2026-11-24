import '../capabilities/i_timed.dart';

/// The match clock: the session resumes it on entering a state where it runs
/// and pauses it on entering any other (`IMatchState.clockRuns`).
///
/// Dependency Inversion: the session holds this interface, not `MatchTimer`,
/// so whoever assembles a match injects the timer (a test injects a fake).
/// Interface Segregation: only the session holds these controls; everyone
/// else (scoring, the outer layers) reads only the [ITimed] it extends. Undo
/// and redo never rewind it (FIT-11).
abstract interface class IMatchTimer implements ITimed {
  /// Stops counting; the time so far is kept. No effect when the clock is
  /// already stopped.
  void pause();

  /// Counts on from the time so far; on a clock that has never run, this
  /// starts it from zero. No effect when the clock is already running.
  void resume();
}
