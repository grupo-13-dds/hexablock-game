import 'i_command.dart';
import 'i_command_history.dart';

/// The history of a variant without undo: it runs each command and keeps
/// none.
///
/// Null Object pattern: it answers exactly what an empty history answers
/// (nothing to undo or redo), so the engine and the match states use every
/// history the same way, with no null checks and no type checks. Command
/// pattern: an invoker that only invokes. A variant without undo (Lines,
/// LIN-10) gets it from its factory, so no class of that variant
/// implements `IUndoable` itself.
final class NoHistory implements ICommandHistory {
  /// Creates the history.
  const NoHistory();

  /// Runs [command] without recording it; returns whether it took effect.
  @override
  bool run(ICommand command) => command.execute();

  /// Always false: nothing is kept to take back.
  @override
  bool get canUndo => false;

  /// Always false: nothing is kept to put back.
  @override
  bool get canRedo => false;

  /// Does nothing and returns false.
  @override
  bool undo() => false;

  /// Does nothing and returns false.
  @override
  bool redo() => false;
}
