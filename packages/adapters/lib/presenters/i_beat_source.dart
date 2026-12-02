import 'beat.dart';

/// Gives the steps of the last move, as the screen shows them.
///
/// `MatchPresenter` asks for them after each action; each game's
/// choreographer (`LinesChoreographer`, `MergeChoreographer`,
/// `FitChoreographer`) implements it from the events it heard. A step names
/// its cells by their coordinates' keys, the same keys the view model's
/// cells carry, so it needs nothing from the game's state.
abstract interface class IBeatSource {
  /// The steps of what happened since the last call, in order; an action
  /// that moved nothing gives none.
  List<Beat> takeBeats();
}
