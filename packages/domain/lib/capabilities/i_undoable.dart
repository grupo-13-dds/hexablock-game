/// The capability of taking moves back and forward again.
///
/// Interface Segregation: the command history is the one that has it. Every
/// match has a history, chosen by its variant's factory; a variant without
/// undo (Lines) gets `NoHistory`, which never has a move to take back. So the
/// capability is a strategy the factory picks, not a type a game implements
/// (the README's ISP section records the trade-off). The outer layers never
/// see it: they undo and redo through the engine's `undo` and `redo` requests.
abstract interface class IUndoable {
  /// Whether there is a move to take back.
  bool get canUndo;

  /// Whether there is a taken-back move to play again.
  bool get canRedo;

  /// Takes the last move back; returns whether anything was undone.
  bool undo();

  /// Plays the last taken-back move again; returns whether anything was redone.
  bool redo();
}
