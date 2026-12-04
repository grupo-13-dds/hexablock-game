import 'beat.dart';

/// Gives the steps of the last move, as the screen shows them.
///
/// `MatchPresenter` asks for them after each action, with the game state
/// after it; each game's choreographer (`LinesChoreographer`,
/// `MergeChoreographer`, `FitChoreographer`) implements it from the events
/// it heard. [TState] is the presenter's own game state: the board after
/// the move tells each cell's index on the screen.
abstract interface class IBeatSource<TState> {
  /// The steps of what happened since the last call, in order, read
  /// against [after]; an action that moved nothing gives none.
  List<Beat> takeBeats(TState after);
}
