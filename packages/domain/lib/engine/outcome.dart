/// How a match stands after a turn.
///
/// The rules answer it (`IGameRules.evaluate`) and `ResolvingState` turns
/// each value into the next phase: [playing] into playing, [won] into
/// victory and [lost] into game over.
///
/// The set of outcomes is closed on purpose, like `MatchPhase`: every
/// variant's match either goes on or ends won or lost, and `ResolvingState`
/// switches over the three exhaustively, so a new outcome fails to compile
/// where it is not handled. The trade-off: a variant that needs another
/// outcome (a draw, or "level cleared, go on to the next one") edits this
/// enum and `ResolvingState`, two files of the engine, together with a new
/// match state for it.
///
/// The outcome is asked for only after a play, an undo or a redo. A match
/// therefore cannot end by itself, for example when a time limit runs out
/// with no move made: that needs a new request on `IMatchState` and
/// `IGameEngine` (a tick), which every match state then answers.
enum Outcome {
  /// The match goes on.
  playing,

  /// The player has won.
  won,

  /// The player has lost.
  lost,
}
