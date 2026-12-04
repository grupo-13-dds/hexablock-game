import '../contracts/i_clonable.dart';
import 'events/i_domain_event.dart';
import 'game_result.dart';
import 'i_game_state.dart';
import 'i_outcome.dart';
import 'turn_result.dart';
import 'action_result.dart';

/// The rules of one variant: which moves are legal, what a turn does and how
/// the match stands.
///
/// Strategy pattern: the strategy. The engine plays any variant through this
/// interface and never learns which one it holds. [TEvent] is the game's
/// event family, the type of the events its turns report.
abstract interface class IGameRules<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>,
  TEvent extends IDomainEvent
> {
  /// Checks whether [move] is legal in [state].
  ///
  /// It has no side effects: it draws nothing from the random generator and
  /// changes nothing, not even [state]. The engine never calls it on its
  /// own: [takeTurn] runs it as its first step, and a caller that only asks
  /// whether a move is legal can use it without playing the move.
  ActionResult validate(TState state, TMove move);

  /// Plays [move] on a copy of [state] and returns the result; [state] itself
  /// is never changed.
  TurnResult<TState, TEvent> takeTurn(TState state, TMove move);

  /// Tells whether the match is still going, won or lost in [state].
  IOutcome evaluate(TState state);

  /// The result of a match that ended in [state] after [elapsed] of playing
  /// time. It is asked for once, when a move ends the match, by the outcome
  /// that ended it, which says whether the match was [won]; the rules never
  /// judge the end of the match a second time.
  GameResult conclude(TState state, Duration elapsed, {required bool won});
}
