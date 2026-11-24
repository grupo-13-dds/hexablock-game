import '../engine/action_result.dart';

/// The capability of pausing a match and resuming it.
///
/// Interface Segregation: a client that only pauses and resumes, such as the
/// application layer's pause and resume use cases, depends on these two
/// requests and nothing else of the match. Every match has it: `IGameSession`
/// implements it, so both sessions offer it. Pause and resume are requests,
/// like a move: the session sends them to its current match state, so only
/// playing accepts a pause and only paused accepts a resume, and the clock
/// stops while the match is paused.
abstract interface class IPausable {
  /// Pauses the match and its clock. Gives back whether the match accepted
  /// the request in its phase and, if not, the reason.
  ActionResult pause();

  /// Resumes a paused match and its clock.
  ActionResult resume();
}
