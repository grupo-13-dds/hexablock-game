import '../contracts/i_clonable.dart';
import 'commands/i_command_history.dart';
import 'events/i_domain_event.dart';
import 'game_engine.dart';
import 'i_game_rules.dart';
import 'i_game_state.dart';
import 'action_result.dart';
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
/// refuse a request with [reject].
abstract interface class IMatchContext<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
> {
  /// The live game state, not a copy.
  TState get state;

  /// The rules of the variant being played.
  IGameRules<TCell, TMove, TState> get rules;

  /// The playing time so far, for the result of a match that ends.
  Duration get elapsed;

  /// The undo history; a variant without undo has a `NoHistory`.
  ICommandHistory get history;

  /// Saves the game state as it is now. The state holds its piece source
  /// and its random generator, so they are saved with it.
  StateMemento<TState> capture();

  /// Puts back the game state saved in [memento], and with it what comes
  /// next. The playing time and the move count are never touched.
  void restore(StateMemento<TState> memento);

  /// Makes the accepted turn [result] part of the match: its state becomes
  /// the game state and the move count adds 1. It is the only way a move
  /// is counted; the match's clock and count are the engine's own and are
  /// not reachable from here.
  void commit(TurnResult<TState> result);

  /// Announces [events] while the state being left is still current, then
  /// makes [next] the current state, announces `MatchStateChanged` for its
  /// phase last, and gives back an accepted result. A listener therefore
  /// hears what happened before it hears the phase that follows. At the
  /// switch, the clock is resumed if it runs in [next] (`clockRuns`) and
  /// paused otherwise.
  ActionResult transitionTo(
    IMatchState<TCell, TMove, TState> next, {
    List<IDomainEvent> events = const [],
  });

  /// Refuses the request being handled: announces `MoveRejected` with
  /// [reason] and gives back a rejected result with it.
  ActionResult reject(String reason);
}
