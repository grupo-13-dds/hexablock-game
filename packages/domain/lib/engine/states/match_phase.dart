/// The phase a match is in: one value per match state.
///
/// State pattern: the typed name of each concrete state. The session reports
/// its current phase with it and announces it in `MatchStateChanged`, so
/// callers compare phases by value: a renamed or missing phase fails to
/// compile instead of silently matching no text.
///
/// The set of phases is closed on purpose, like the requests of
/// `IMatchState`: the assignment names these six, and callers switch over
/// them exhaustively, so a new phase fails to compile wherever it is not
/// handled.
enum MatchPhase {
  /// The match has not started.
  menu,

  /// The match is running and waits for the next move.
  playing,

  /// The match is paused and its clock stopped.
  paused,

  /// A play, an undo or a redo is being resolved.
  resolving,

  /// The match was won; this is final.
  victory,

  /// The match was lost; this is final.
  gameOver,
}
