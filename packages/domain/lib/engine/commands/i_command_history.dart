/// Takes back and puts back the moves of a match: the history as its match
/// states see it.
///
/// Command pattern: the history of done commands, in its narrow view. The
/// match states take moves back and put them back through it, so every undo
/// and redo follows the match's rules and is announced; they never record a
/// move or read the list of moves. Its owner, `UndoableGameSession`, holds
/// the wide view, `IHistoryRecord`, records each move that took effect there
/// and hands the states only this one (Interface Segregation). A match
/// without undo (Lines) has no history at all.
abstract interface class ICommandHistory {
  /// Whether there is a command to take back.
  bool get canUndo;

  /// Whether there is a taken-back command to do again.
  bool get canRedo;

  /// Takes the last command back; returns whether anything was undone.
  bool undo();

  /// Does the last taken-back command again; returns whether anything was
  /// redone.
  bool redo();
}
