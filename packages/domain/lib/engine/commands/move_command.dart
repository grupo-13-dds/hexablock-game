import '../../contracts/i_clonable.dart';
import '../game_engine.dart';
import '../i_game_state.dart';
import '../i_match_context.dart';
import '../turn_result.dart';
import 'i_command.dart';

/// One move wrapped as a command.
///
/// Command pattern: the concrete command, shared by every variant; the match
/// context is its receiver. Memento pattern: a caretaker. It keeps the
/// [StateMemento] from before its move, for [undo], and the one from after,
/// for [redo], so a redo puts the turn back without running the rules again.
final class MoveCommand<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements ICommand {
  /// Creates the command that plays [_move] in the match [_ctx].
  MoveCommand(this._ctx, this._move);

  final IMatchContext<TCell, TMove, TState> _ctx;
  final TMove _move;
  StateMemento<TState>? _before;
  StateMemento<TState>? _after;
  TurnResult<TState>? _result;

  /// The result of [execute], or null before it ran.
  TurnResult<TState>? get result => _result;

  /// Saves the match, asks the rules for the turn and commits it when it was
  /// accepted. A rejected move restores the saved point, which also rewinds
  /// any number the rules drew; so does a move whose rules throw.
  @override
  bool execute() {
    final before = _ctx.capture();
    _before = before;
    final TurnResult<TState> result;
    try {
      result = _ctx.rules.takeTurn(_ctx.state, _move);
    } catch (_) {
      _ctx.restore(before);
      rethrow;
    }
    _result = result;
    if (!result.accepted) {
      _ctx.restore(before);
      return false;
    }
    _ctx.commit(result);
    _after = _ctx.capture();
    return true;
  }

  /// Puts the match back to how it was before the move.
  @override
  void undo() => _ctx.restore(
    _before ?? (throw StateError('The move has not been played.')),
  );

  /// Puts the match back to how it was after the move. The rules never run
  /// again.
  @override
  void redo() => _ctx.restore(
    _after ?? (throw StateError('The move has not been played.')),
  );
}
