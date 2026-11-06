import '../../contracts/i_clonable.dart';
import '../i_game_rules.dart';
import '../i_game_state.dart';
import '../outcome.dart';
import '../turn_result.dart';
import 'i_command.dart';
import 'state_memento.dart';

/// One move wrapped as a command.
///
/// Command pattern: the concrete command, shared by every variant. Memento
/// pattern: it keeps the state before the move so [undo] can put it back. It
/// reads and writes the live state through the functions the engine gives it,
/// and keeps the result of its last run (accepted or not) in [result].
///
/// It is where a turn becomes part of the game: it adds the turn's final
/// points (after every decorator) to the score, once, stores the new state,
/// and only then asks the rules for the [outcome], so the outcome always sees
/// the final score.
final class MoveCommand<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements ICommand {
  /// Creates the command for [move].
  MoveCommand({
    required IGameRules<TCell, TMove, TState> rules,
    required TMove move,
    required TState Function() readState,
    required void Function(TState state) writeState,
  }) : _rules = rules,
       _move = move,
       _readState = readState,
       _writeState = writeState;

  final IGameRules<TCell, TMove, TState> _rules;
  final TMove _move;
  final TState Function() _readState;
  final void Function(TState state) _writeState;
  StateMemento<TState>? _before;
  TurnResult<TState>? _result;
  Outcome? _outcome;

  /// The result of the last [execute], or null before the first one.
  TurnResult<TState>? get result => _result;

  /// How the match stood after the last [execute], or null before the first.
  Outcome? get outcome => _outcome;

  @override
  bool execute() {
    final current = _readState();
    final memento = StateMemento<TState>(current);
    final result = _rules.takeTurn(current, _move);
    if (result.accepted) {
      _before = memento;
      result.state.score += result.points;
      _writeState(result.state);
    }
    _result = result;
    _outcome = _rules.evaluate(_readState());
    return result.accepted;
  }

  @override
  void undo() {
    final before = _before;
    if (before != null) _writeState(before.restore());
  }
}
