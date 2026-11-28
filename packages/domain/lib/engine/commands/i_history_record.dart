import 'i_command.dart';
import 'i_command_history.dart';

/// The whole history of a match: the commands it keeps, which can be
/// recorded, read and put back.
///
/// Command pattern: the history of done commands, in its wide view. It adds
/// to [ICommandHistory] what only the history's owner and the saved match
/// need: [record] for the session, which keeps each move that took effect;
/// [done], [undone] and [refill] for `MatchRecorder`, which saves the
/// commands and puts them back when a saved match is opened. The match
/// states get the narrow view instead, so they cannot record or read moves
/// (Interface Segregation). [TCommand] is the kind of command it keeps, so
/// whoever reads it gets the commands as they are (a `MoveCommand`, with its
/// move and saved points) without a cast. A session is never the history: a
/// session's `undo()` answers an `ActionResult`, the history's a `bool`.
abstract interface class IHistoryRecord<TCommand extends ICommand<Object>>
    implements ICommandHistory {
  /// Keeps [command], which has already been executed and took effect, and
  /// forgets anything that was waiting to be redone.
  void record(TCommand command);

  /// The commands that can be taken back, oldest first; a copy that cannot
  /// be changed.
  List<TCommand> get done;

  /// The taken-back commands that can be done again, the next one to redo
  /// first; a copy that cannot be changed.
  List<TCommand> get undone;

  /// Replaces what the history holds with [done] (oldest first) and
  /// [undone] (next to redo first), as [done] and [undone] list them. The
  /// commands are kept as given: none of them runs.
  void refill({required List<TCommand> done, required List<TCommand> undone});
}
