import '../../capabilities/i_undoable.dart';
import 'i_command.dart';

/// Keeps the commands that were run so they can be undone and redone.
///
/// Command pattern: the invoker. Implements [IUndoable]; a variant with no
/// undo simply has no history.
final class CommandHistory implements IUndoable {
  /// Creates a history; with [maxDepth] it keeps only that many commands and
  /// forgets the oldest (Merge uses 1). Without it the history is unbounded.
  CommandHistory({this.maxDepth}) {
    final depth = maxDepth;
    if (depth != null && depth < 1) {
      throw ArgumentError.value(depth, 'maxDepth', 'must be at least 1');
    }
  }

  /// The most commands kept, or null for no limit.
  final int? maxDepth;

  final List<ICommand> _done = [];
  final List<ICommand> _undone = [];

  /// Runs [command]; keeps it (and forgets any redo) only when it took effect.
  bool run(ICommand command) {
    if (!command.execute()) return false;
    _undone.clear();
    _remember(command);
    return true;
  }

  @override
  bool get canUndo => _done.isNotEmpty;

  @override
  bool get canRedo => _undone.isNotEmpty;

  @override
  bool undo() {
    if (_done.isEmpty) return false;
    final command = _done.removeLast()..undo();
    _undone.add(command);
    return true;
  }

  @override
  bool redo() {
    if (_undone.isEmpty) return false;
    final command = _undone.last;
    if (!command.execute()) return false;
    _undone.removeLast();
    _remember(command);
    return true;
  }

  void _remember(ICommand command) {
    _done.add(command);
    final depth = maxDepth;
    if (depth != null && _done.length > depth) _done.removeAt(0);
  }
}
