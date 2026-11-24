import 'i_command.dart';

/// Keeps the commands that took effect so they can be undone and redone.
///
/// Command pattern: the history of done commands. Only `UndoableGameSession`
/// holds one: it records each move command that took effect, so a refused
/// move is never kept, and it hands the history to its match states for
/// undo and redo, so every undo and redo follows the match's rules and is
/// announced. A match without undo (Lines) has no history at all.
abstract interface class ICommandHistory {
  /// Keeps [command], which has already been executed and took effect, and
  /// forgets anything that was waiting to be redone.
  void record(ICommand<Object> command);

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
