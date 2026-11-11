import 'i_command.dart';
import 'i_command_history.dart';

/// Keeps the commands that took effect so they can be undone and redone.
///
/// Command pattern: the history of done commands. It decides when a kept
/// command is taken back or done again, and never looks inside one; the
/// match state that runs a command records it here. Only the match states
/// drive it, through the match context, so every undo and redo follows the
/// match's rules and is announced. It counts nothing: the engine's move
/// counter does.
final class CommandHistory implements ICommandHistory {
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

  final List<ICommand<Object>> _done = [];
  final List<ICommand<Object>> _undone = [];

  /// Keeps [command] and forgets any redo. Only accepted commands are
  /// recorded, so a refused move leaves the redo list as it was.
  @override
  void record(ICommand<Object> command) {
    _undone.clear();
    _remember(command);
  }

  @override
  bool get canUndo => _done.isNotEmpty;

  /// Whether there is a taken-back command to run again. A command that was
  /// undone can always be redone, whatever [maxDepth] is.
  @override
  bool get canRedo => _undone.isNotEmpty;

  /// Takes the last command back and keeps it for redo; returns whether
  /// anything was undone.
  @override
  bool undo() {
    if (_done.isEmpty) return false;
    final command = _done.removeLast()..undo();
    _undone.add(command);
    return true;
  }

  /// Does the last taken-back command again; returns whether anything was
  /// redone.
  @override
  bool redo() {
    if (_undone.isEmpty) return false;
    final command = _undone.removeLast()..redo();
    _remember(command);
    return true;
  }

  void _remember(ICommand<Object> command) {
    _done.add(command);
    final depth = maxDepth;
    if (depth != null && _done.length > depth) _done.removeAt(0);
  }
}
