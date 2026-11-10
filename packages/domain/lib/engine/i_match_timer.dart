import '../capabilities/i_timed.dart';

/// The match clock: the engine resumes it on entering a state where it runs
/// and pauses it on entering any other (`IMatchState.clockRuns`).
///
/// Interface Segregation: the match context exposes these controls; everyone else reads only the [ITimed] it extends. Undo and redo
/// never rewind it (FIT-11).
abstract interface class IMatchTimer implements ITimed {
  /// Starts counting from zero.
  void start();

  /// Stops counting; the time so far is kept. No effect when the clock is
  /// already stopped.
  void pause();

  /// Counts on from the time so far; on a clock that has never run, this
  /// starts it from zero. No effect when the clock is already running.
  void resume();
}
