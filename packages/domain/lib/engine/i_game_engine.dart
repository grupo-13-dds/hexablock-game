import '../contracts/i_clonable.dart';
import 'game_engine.dart';
import 'i_game_rules.dart';
import 'i_game_state.dart';
import 'turn_result.dart';
import 'events/i_domain_event.dart';

/// The board of one match: the game state, the rules that change it, and
/// its saved points.
///
/// Ownership: the engine owns the board only. It holds no phase, no
/// history, no listeners, no clock and no move counter, and it answers no
/// request; the match is the session's (`IGameSession`), which holds an
/// engine. Memento pattern: the originator; [capture] and [restore] save
/// and put back the game state, which holds the match's piece source and
/// random generator. Command pattern: the receiver of each `MoveCommand`,
/// which asks the [rules] for a turn on the live [state] and [commit]s it.
/// The engine depends only on [IGameRules], so it knows no variant.
abstract interface class IGameEngine<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>,
  TEvent extends IDomainEvent
> {
  /// The live game state, not a copy: the session, its match states and the
  /// move commands read it.
  TState get state;

  /// A copy of the current game state: changing it changes nothing.
  TState copyState();

  /// The rules of the variant being played.
  IGameRules<TCell, TMove, TState, TEvent> get rules;

  /// Saves the game state as it is now. The state holds its piece source
  /// and its random generator, so they are saved with it.
  StateMemento<TState> capture();

  /// Puts back the game state saved in [memento], and with it what comes
  /// next. A memento can be restored more than once.
  void restore(StateMemento<TState> memento);

  /// Makes the accepted turn [result] part of the board: its state becomes
  /// the game state. It counts nothing; the session counts the move.
  void commit(TurnResult<TState, TEvent> result);
}
