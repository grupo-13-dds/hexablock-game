/// A request sent to a match: start, pause, resume, play a move, undo or
/// redo.
///
/// State pattern: the requests the context hands to its current state. Each
/// action is an immutable value with no behaviour; the state decides what it
/// means. The set is sealed, so a state's `switch` over it is checked to be
/// complete. [TMove] is the variant's move type: every action except
/// [PlayMove] extends `MatchAction<Never>`, which fits any match, while a
/// [PlayMove] of the wrong move type does not compile.
sealed class MatchAction<TMove> {
  const MatchAction();
}

/// Starts the match.
final class StartMatch extends MatchAction<Never> {
  /// Creates the action.
  const StartMatch();
}

/// Pauses the match.
final class PauseMatch extends MatchAction<Never> {
  /// Creates the action.
  const PauseMatch();
}

/// Resumes a paused match.
final class ResumeMatch extends MatchAction<Never> {
  /// Creates the action.
  const ResumeMatch();
}

/// Plays [move].
final class PlayMove<TMove> extends MatchAction<TMove> {
  /// Creates the action that plays [move].
  const PlayMove(this.move);

  /// The move to play.
  final TMove move;
}

/// Takes the last move back.
final class UndoMove extends MatchAction<Never> {
  /// Creates the action.
  const UndoMove();
}

/// Puts the last taken-back move back.
final class RedoMove extends MatchAction<Never> {
  /// Creates the action.
  const RedoMove();
}
