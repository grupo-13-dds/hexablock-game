import '../contracts/i_clonable.dart';
import 'commands/i_command_history.dart';
import 'game_engine.dart';
import 'i_game_rules.dart';
import 'i_game_state.dart';
import 'turn_result.dart';

/// Everything a match state or a command is allowed to see of the match.
///
/// State pattern: the face of the context that its states see. Command
/// pattern: the receiver that `MoveCommand` acts on. Memento pattern: the
/// originator's operations, [capture] and [restore]. The engine implements it
/// itself and passes itself, typed as this interface, so states and commands
/// never see the engine's public face, and outer layers, which hold another
/// interface, never see this one. It has no way to change the phase: a state
/// returns its next phase instead.
abstract interface class IMatchContext<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
> {
  /// The live game state, not a copy.
  TState get state;

  /// The rules of the variant being played.
  IGameRules<TCell, TMove, TState> get rules;

  /// The undo history, or null when the variant has no undo.
  ICommandHistory? get history;

  /// Saves the game state and the random generator as they are now.
  StateMemento<TState> capture();

  /// Puts back the game state and the generator saved in [memento]. The
  /// generator is moved in place, so the rules that hold it keep drawing
  /// from the restored point.
  void restore(StateMemento<TState> memento);

  /// Makes the accepted turn [result] part of the match: its state becomes
  /// the game state.
  void commit(TurnResult<TState> result);
}
