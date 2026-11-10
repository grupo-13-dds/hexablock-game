import '../capabilities/i_timed.dart';

/// The match clock as the match states drive it: they start, pause and
/// resume it when the phase changes.
///
/// Interface Segregation: the states see these controls through the match
/// context; everyone else reads only the [ITimed] it extends. Undo and redo
/// never rewind it (FIT-11).
abstract interface class IMatchTimer implements ITimed {
  /// Starts counting from zero.
  void start();

  /// Stops counting; the time so far is kept.
  void pause();

  /// Continues counting after a pause.
  void resume();
}
