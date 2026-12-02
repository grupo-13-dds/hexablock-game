import '../contracts/i_clonable.dart';
import 'events/i_domain_event.dart';
import 'events/i_match_event.dart';
import 'i_game_rules.dart';
import 'i_game_state.dart';
import 'action_result.dart';
import 'states/i_match_state.dart';
import 'turn_result.dart';

/// Everything a match state (or an outcome) is allowed to see of the match.
///
/// State pattern: the face of the context that its states see. Each session
/// (`GameSession`, `UndoableGameSession`) implements it itself and passes
/// itself, typed as this interface, to its current state, so states never
/// see the session's public face (`IGameSession`). The outer layers hold
/// `IGameSession` instead, which has none of these members; only the code
/// that assembles a match holds a concrete session. States change the
/// phase directly, with [transitionTo], and refuse a request with
/// [reject]. The history is not here: only `UndoableGameSession` has one,
/// and it hands it to the state's `undo` and `redo` itself.
abstract interface class IMatchContext<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
> {
  /// The live game state, not a copy.
  TState get state;

  /// The rules of the variant being played.
  ///
  /// The match states are blind to the game's own events on purpose: the
  /// session announces a move's events itself in [playTurn], so this face
  /// names them only as `IDomainEvent` and needs no `TEvent`.
  IGameRules<TCell, TMove, TState, IDomainEvent> get rules;

  /// The playing time so far, for the result of a match that ends.
  Duration get elapsed;

  /// Plays the turn [move] on the board and gives back its result. An
  /// accepted turn is committed and counted (and, in a session with undo,
  /// recorded), and then its own events are announced on the turn channel,
  /// all before this returns; a refused turn leaves the board as it was and
  /// announces nothing.
  TurnResult<TState, IDomainEvent> playTurn(TMove move);

  /// Announces [events] on the match channel while the state being left is
  /// still current, then makes [next] the current state and gives back an
  /// accepted result. At the switch, the clock is resumed if it runs in
  /// [next] (`clockRuns`) and paused otherwise.
  ActionResult transitionTo(
    IMatchState<TCell, TMove, TState> next, {
    List<IMatchEvent> events = const [],
  });

  /// Refuses the request being handled: announces `MoveRejected` with
  /// [reason] and gives back a rejected result with it.
  ActionResult reject(String reason);
}
