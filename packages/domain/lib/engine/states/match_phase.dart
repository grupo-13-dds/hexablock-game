/// The phase a match is in: one value per match state.
///
/// State pattern: the typed name of each concrete state. The session reports
/// its current phase with it, so callers compare phases by value: a renamed or missing phase fails to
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

  /// The match was won. This is final, except for a victory the player may
  /// keep playing (`ContinuableVictoryState`, Merge's MRG-08), whose resume
  /// goes back to playing.
  victory,

  /// The match was lost; this is final.
  gameOver;

  /// Whether a match in this phase stays kept for the player to come back
  /// to: every phase but [victory]. It does not say play can resume: a lost
  /// match is kept, but it only comes back on its game-over screen until a
  /// new game replaces it (LIN-14, MRG-14); a won one is forgotten by the
  /// application, even one the player may keep playing, which is kept
  /// again once played on (MRG-14).
  bool get isKept => switch (this) {
    victory => false,
    menu || playing || paused || resolving || gameOver => true,
  };
}
