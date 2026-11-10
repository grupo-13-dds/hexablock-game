import '../../capabilities/i_move_counted.dart';
import 'i_command.dart';
import 'i_command_history.dart';

/// Keeps the commands that were run so they can be undone and redone.
///
/// Command pattern: the invoker. It decides when a command runs, is taken
/// back or runs again, and never looks inside one. Only the match states
/// drive it, through the match context, so every undo and redo follows the
/// match's rules and is announced.
///
/// Until the engine owns a move counter, it also counts the moves made
/// ([IMoveCounted]): only [run] adds one, so undo and redo leave the count as
/// it was. Fit rates a level by this count.
final class CommandHistory implements ICommandHistory, IMoveCounted {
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
  int _moves = 0;

  /// The moves run so far, counting the one being run while it runs, so a
  /// rule that reads the count during the move sees its own move. A move
  /// that is rejected, or that throws, is not counted.
  @override
  int get moves => _moves;

  /// Runs [command]; keeps it and forgets any redo only when it took effect,
  /// so a rejected command leaves the redo list as it was.
  @override
  bool run(ICommand command) {
    _moves++;
    var took = false;
    try {
      took = command.execute();
    } finally {
      if (!took) _moves--;
    }
    if (!took) return false;
    _undone.clear();
    _remember(command);
    return true;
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

  void _remember(ICommand command) {
    _done.add(command);
    final depth = maxDepth;
    if (depth != null && _done.length > depth) _done.removeAt(0);
  }
}
