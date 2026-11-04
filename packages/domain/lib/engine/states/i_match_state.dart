/// One phase of a match, deciding what each action does.
///
/// State pattern: the state. Each action returns the state that follows; an
/// action that does not fit the phase returns the same state and announces a
/// rejection.
abstract interface class IMatchState<TMove extends Object> {
  /// The name of the phase.
  String get name;

  /// Starts the match.
  IMatchState<TMove> start();

  /// Plays [move].
  IMatchState<TMove> play(TMove move);

  /// Pauses the match.
  IMatchState<TMove> pause();

  /// Continues a paused match.
  IMatchState<TMove> resume();

  /// Takes the last move back.
  IMatchState<TMove> undo();

  /// Plays the last undone move again.
  IMatchState<TMove> redo();
}
