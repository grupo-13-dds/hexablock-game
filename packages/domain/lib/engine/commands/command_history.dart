import '../../capabilities/i_move_counted.dart';
import 'i_command.dart';

/// Keeps the commands that were run so they can be undone and redone.
///
/// Command pattern: the invoker. A variant with no undo simply has no
/// history. Only the match states drive it, through the engine, so every undo
/// and redo follows the match's rules and is announced; the UI reaches undo
/// through the engine's IUndoable, never through the history.
///
/// `TCommand extends ICommand`: the history hands back the command it ran,
/// already typed (the engine keeps `MoveCommand`s), so no caller has to check
/// or cast what it gets.
///
/// It also counts the moves made ([IMoveCounted]): only [run] adds one, so
/// undo and redo leave the count as it was. Fit rates a level by this count.
final class CommandHistory<TCommand extends ICommand> implements IMoveCounted {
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

  final List<TCommand> _done = [];
  final List<TCommand> _undone = [];
  int _moves = 0;

  /// The moves run so far, counting the one being run while it runs, so a
  /// rule that reads the count during the move sees its own move. A move
  /// that is rejected, or that throws, is not counted.
  @override
  int get moves => _moves;

  /// Runs [command]; keeps it (and forgets any redo) only when it took effect.
  bool run(TCommand command) {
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

  /// Whether there is a command to take back.
  bool get canUndo => _done.isNotEmpty;

  /// Whether there is a taken-back command to run again.
  bool get canRedo => _undone.isNotEmpty;

  /// Takes the last command back; returns whether anything was undone.
  bool undo() {
    if (_done.isEmpty) return false;
    final command = _done.removeLast()..undo();
    _undone.add(command);
    return true;
  }

  /// Runs the last taken-back command again and returns it, or null when
  /// there is none. A command that does not take effect stays redoable.
  TCommand? redo() {
    if (_undone.isEmpty) return null;
    final command = _undone.last;
    if (!command.execute()) return command;
    _undone.removeLast();
    _remember(command);
    return command;
  }

  void _remember(TCommand command) {
    _done.add(command);
    final depth = maxDepth;
    if (depth != null && _done.length > depth) _done.removeAt(0);
  }
}
