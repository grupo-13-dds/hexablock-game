import '../../shared/optional.dart';
import 'i_command.dart';
import 'i_move_history.dart';

/// Keeps the commands that took effect so they can be undone and redone.
///
/// Command pattern: the history of done commands. It decides when a kept
/// command is taken back or done again, and never looks inside one;
/// `UndoableGameSession` records each move command that took effect here.
/// Only the match states take moves back or put them back, with the history
/// the session hands them, so every undo and redo follows the match's rules
/// and is announced. It counts nothing: the session's move counter does.
/// [TCommand] is the kind of command it keeps (`MoveCommand` in a match), so
/// `SavedMatchConverter` reads and refills the commands without a cast.
final class CommandHistory<TCommand extends ICommand<Object>>
    implements IMoveHistory<TCommand> {
  /// Creates a history that keeps every command (Fit uses it).
  CommandHistory() : _limit = const Optional.none();

  /// Creates a history that keeps only the last [depth] commands and forgets
  /// the oldest (Merge uses 1).
  ///
  /// Throws [ArgumentError] when [depth] is below 1.
  CommandHistory.limited(int depth) : _limit = Optional.of(depth) {
    if (depth < 1) {
      throw ArgumentError.value(depth, 'depth', 'must be at least 1');
    }
  }

  /// The most commands kept; nothing when created without a limit. Callers
  /// never pass or read it: they pick a constructor.
  final Optional<int> _limit;

  final List<TCommand> _done = [];

  /// The taken-back commands, the next one to redo LAST.
  final List<TCommand> _undone = [];

  /// Keeps [command] and forgets any redo. Only accepted commands are
  /// recorded, so a refused move leaves the redo list as it was.
  @override
  void record(TCommand command) {
    _undone.clear();
    _remember(command);
  }

  @override
  List<TCommand> get done => List.unmodifiable(_done);

  @override
  List<TCommand> get undone => List.unmodifiable(_undone.reversed);

  /// Keeps only the newest of [done] when they are more than the limit, as
  /// recording them one by one would; a taken-back command can always be
  /// redone, so every one of [undone] is kept.
  @override
  void refill({required List<TCommand> done, required List<TCommand> undone}) {
    _done.clear();
    _undone
      ..clear()
      ..addAll(undone.reversed);
    done.forEach(_remember);
  }

  @override
  bool get canUndo => _done.isNotEmpty;

  /// Whether there is a taken-back command to run again. A command that was
  /// undone can always be redone, whatever the limit is.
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

  void _remember(TCommand command) {
    _done.add(command);
    _limit.fold(
      some: (limit) {
        if (_done.length > limit) _done.removeAt(0);
      },
      none: () {},
    );
  }
}
