import '../../contracts/i_clonable.dart';
import '../../shared/optional.dart';
import '../game_engine.dart';
import '../i_game_engine.dart';
import '../i_game_state.dart';
import '../turn_result.dart';
import 'i_command.dart';

/// One move wrapped as a command.
///
/// Command pattern: the concrete command, shared by every variant; the
/// engine is its receiver. A session creates one per turn (its `playTurn`)
/// and, with undo, records it in its history. Memento pattern: a caretaker.
/// It keeps the [StateMemento] from before its move, for [undo], and the one
/// from after, for [redo], so a redo puts the turn back without running the
/// rules again.
final class MoveCommand<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements ICommand<TurnResult<TState>> {
  /// Creates the command that plays [_move] on the board of [_engine].
  MoveCommand(this._engine, this._move);

  final IGameEngine<TCell, TMove, TState> _engine;
  final TMove _move;
  Optional<StateMemento<TState>> _before = Optional.none();
  Optional<StateMemento<TState>> _after = Optional.none();

  /// Saves the board, asks the rules for the turn and commits it when it was
  /// accepted; gives back the turn's result. A rejected move restores the
  /// saved point, which also rewinds any number the rules drew; so does a
  /// move whose rules throw.
  @override
  TurnResult<TState> execute() {
    final before = _engine.capture();
    _before = Optional.of(before);
    final TurnResult<TState> result;
    try {
      result = _engine.rules.takeTurn(_engine.state, _move);
    } catch (_) {
      _engine.restore(before);
      rethrow;
    }
    if (!result.accepted) {
      _engine.restore(before);
      return result;
    }
    _engine.commit(result);
    _after = Optional.of(_engine.capture());
    return result;
  }

  /// Puts the board back to how it was before the move.
  @override
  void undo() => _engine.restore(_played(_before));

  /// Puts the board back to how it was after the move. The rules never run
  /// again.
  @override
  void redo() => _engine.restore(_played(_after));

  /// The saved point [copy] holds; throws [StateError] before the move was
  /// played, when it holds nothing.
  StateMemento<TState> _played(Optional<StateMemento<TState>> copy) =>
      copy.fold(
        some: (memento) => memento,
        none: () => throw StateError('The move has not been played.'),
      );
}
