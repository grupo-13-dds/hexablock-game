import '../contracts/i_clonable.dart';
import 'i_game_state.dart';
import 'outcome.dart';
import 'turn_result.dart';
import 'validation.dart';

/// The rules of one variant: which moves are legal, what a turn does and how
/// the match stands.
///
/// Strategy pattern: the strategy. The engine plays any variant through this
/// interface and never learns which one it holds. Decorators also implement it.
abstract interface class IGameRules<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
> {
  /// Checks whether [move] is legal in [state].
  ///
  /// It has no side effects: it draws nothing from the random generator and
  /// changes nothing, not even [state]. The playing state calls it before
  /// any snapshot exists, so nothing it did could be rewound.
  Validation validate(TState state, TMove move);

  /// Plays [move] on a copy of [state] and returns the result; [state] itself
  /// is never changed.
  TurnResult<TState> takeTurn(TState state, TMove move);

  /// Tells whether the match is still going, won or lost in [state].
  Outcome evaluate(TState state);
}
