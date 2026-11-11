/// A request sent to a match: start, pause, resume, play a move, undo or
/// redo.
///
/// State pattern: the requests the context hands to its current state. Each
/// action is an immutable value with no behaviour; the state decides what it
/// means, and refuses every action it does not accept. The set is open: a new
/// action is a new class implementing this interface, plus edits only to the
/// states that accept it. [TMove] is the variant's move type: every action
/// except `PlayMove` implements `IMatchAction<Never>`, which fits any match,
/// while a `PlayMove` of the wrong move type does not compile. Each action's
/// `toString()` is its name, which a refusal's technical reason quotes.
abstract interface class IMatchAction<TMove> {}

/// Starts the match.
final class StartMatch implements IMatchAction<Never> {
  /// Creates the action.
  const StartMatch();

  @override
  String toString() => 'StartMatch';
}

/// Pauses the match.
final class PauseMatch implements IMatchAction<Never> {
  /// Creates the action.
  const PauseMatch();

  @override
  String toString() => 'PauseMatch';
}

/// Resumes a paused match.
final class ResumeMatch implements IMatchAction<Never> {
  /// Creates the action.
  const ResumeMatch();

  @override
  String toString() => 'ResumeMatch';
}

/// Plays [move].
final class PlayMove<TMove> implements IMatchAction<TMove> {
  /// Creates the action that plays [move].
  const PlayMove(this.move);

  /// The move to play.
  final TMove move;

  @override
  String toString() => 'PlayMove';
}

/// Takes the last move back.
final class UndoMove implements IMatchAction<Never> {
  /// Creates the action.
  const UndoMove();

  @override
  String toString() => 'UndoMove';
}

/// Puts the last taken-back move back.
final class RedoMove implements IMatchAction<Never> {
  /// Creates the action.
  const RedoMove();

  @override
  String toString() => 'RedoMove';
}
