import '../outcome.dart';

/// One phase of a match, deciding which phase follows each action.
///
/// State pattern: the state. A state only decides: it holds no reference to
/// the engine and does no work. Each transition returns the state that
/// follows; one the phase does not allow returns the same state (or null for
/// [beginTurn]) and [refusalReason] says why. The engine does the work and
/// stores whatever state it is given back.
abstract interface class IMatchState<TMove extends Object> {
  /// The name of the phase.
  String get name;

  /// Why this phase refuses the actions it does not allow.
  String get refusalReason;

  /// Whether a move can be taken back in this phase.
  bool get allowsUndo;

  /// The state after the match starts.
  IMatchState<TMove> start();

  /// The state while a turn (a play or a redo) is resolved, or null when this
  /// phase refuses the move.
  IMatchState<TMove>? beginTurn();

  /// The state a resolving turn lands on, picked by its [outcome].
  IMatchState<TMove> endTurn(Outcome outcome);

  /// The state after the match pauses.
  IMatchState<TMove> pause();

  /// The state after a paused match continues.
  IMatchState<TMove> resume();

  /// The state after a move was taken back. Only phases that [allowsUndo]
  /// are asked; a match that was over is running again.
  IMatchState<TMove> afterUndo();
}
