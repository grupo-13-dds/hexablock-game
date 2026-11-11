import '../../capabilities/i_undoable.dart';
import 'i_command.dart';

/// Keeps the commands that took effect so they can be undone and redone.
///
/// Command pattern: the history of done commands. The match state that runs
/// a command (the invoker) records it here only when it took effect, so a
/// refused move is never kept. Only the match states drive it, through the
/// match context, so every undo and redo follows the match's rules and is
/// announced. A variant with no undo has a `NoHistory`, the Null Object.
abstract interface class ICommandHistory implements IUndoable {
  /// Keeps [command], which has already been executed and took effect, and
  /// forgets anything that was waiting to be redone.
  void record(ICommand<Object> command);
}
