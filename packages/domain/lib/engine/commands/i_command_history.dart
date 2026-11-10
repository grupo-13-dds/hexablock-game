import '../../capabilities/i_undoable.dart';
import 'i_command.dart';

/// Keeps the commands that were run so they can be undone and redone.
///
/// Command pattern: the invoker. Only the match states drive it, through the
/// match context, so every undo and redo follows the match's rules and is
/// announced. A variant with no undo has a `NoHistory`, the Null Object.
abstract interface class ICommandHistory implements IUndoable {
  /// Runs [command] and keeps it when it took effect; returns whether it did.
  bool run(ICommand command);
}
