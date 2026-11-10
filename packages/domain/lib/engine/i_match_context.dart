import '../capabilities/i_move_counted.dart';
import '../contracts/i_clonable.dart';
import 'commands/i_command_history.dart';
import 'events/i_domain_event.dart';
import 'game_engine.dart';
import 'i_game_rules.dart';
import 'i_game_state.dart';
import 'i_match_timer.dart';
import 'states/action_result.dart';
import 'states/i_match_state.dart';
import 'turn_result.dart';

/// Everything a match state or a command is allowed to see of the match.
///
/// State pattern: the face of the context that its states see. Command
/// pattern: the receiver that `MoveCommand` acts on. Memento pattern: the
/// originator's operations, [capture] and [restore]. The engine implements it
/// itself and passes itself, typed as this interface, so states and commands
/// never see the engine's public face. Outer layers hold `IGameEngine`
/// instead, which has none of these members; the concrete `GameEngine` has
/// both faces, so only the composition root, which builds it, should hold
/// that type. States change the phase directly, with [transitionTo], and
/// refuse an action with [reject].
abstract interface class IMatchContext<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
> {
  /// The live game state, not a copy.
  TState get state;

  /// The rules of the variant being played.
  IGameRules<TCell, TMove, TState> get rules;

  /// The undo history; a variant without undo has a `NoHistory`.
  ICommandHistory get history;

  /// The match clock; states start, pause and resume it with the phase.
  IMatchTimer get timer;

  /// The moves made so far, read-only: only [commit] adds one.
  IMoveCounted get moveCounter;

  /// Saves the game state and the random generator as they are now.
  StateMemento<TState> capture();

  /// Puts back the game state and the generator saved in [memento]. The
  /// generator is moved in place, so the rules that hold it keep drawing
  /// from the restored point. The timer and the move counter are never
  /// touched.
  void restore(StateMemento<TState> memento);

  /// Makes the accepted turn [result] part of the match: its state becomes
  /// the game state and the move counter adds 1.
  void commit(TurnResult<TState> result);

  /// Makes [next] the current state, announces `MatchStateChanged` for its
  /// phase and then [events], and gives back an accepted result. The clock
  /// follows the phase entered: it starts or resumes in playing and stops in
  /// paused, victory and game over.
  ActionResult transitionTo(
    IMatchState<TCell, TMove, TState> next, {
    List<IDomainEvent> events = const [],
  });

  /// Refuses the action being handled: announces `MoveRejected` with
  /// [reason] and gives back a rejected result with it.
  ActionResult reject(String reason);
}
