import '../contracts/i_clonable.dart';
import 'i_game_engine.dart';
import 'i_game_rules.dart';
import 'i_game_state.dart';
import 'turn_result.dart';
import 'events/i_domain_event.dart';

part 'commands/state_memento.dart';

/// The board of one match of any variant: the game state, the rules and the
/// saved points.
///
/// Ownership: the engine owns the board only. The match (its phase, the
/// listeners, the clock, the move count and, with undo, the history) is the
/// session's: `GameSession` or `UndoableGameSession` holds an engine and
/// passes it to each `MoveCommand`. The engine answers no request, so it
/// is not the State pattern's context nor the Observer pattern's subject.
///
/// Memento pattern: the originator. Only this library can read a
/// [StateMemento], because that file is part of it. Command pattern: the
/// receiver of each `MoveCommand`. The engine depends only on [IGameRules],
/// so it knows no variant.
final class GameEngine<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>,
  TEvent extends IDomainEvent
>
    implements IGameEngine<TCell, TMove, TState, TEvent> {
  /// Creates the board of a match played by [_rules] that starts from
  /// [initialState] (copied, so the caller's object is never changed).
  ///
  /// The engine does not assemble a match. The application layer's
  /// `StartGameUseCase` assembles a new one, and `SavedMatchConverter` a
  /// reopened one: each creates the engine and hands it to the session the
  /// variant's factory creates. The tests assemble matches the same way.
  GameEngine(this._rules, TState initialState) : _state = initialState.clone();

  final IGameRules<TCell, TMove, TState, TEvent> _rules;
  TState _state;

  @override
  TState get state => _state;

  @override
  TState copyState() => _state.clone();

  @override
  IGameRules<TCell, TMove, TState, TEvent> get rules => _rules;

  /// Saves a clone of the game state.
  @override
  StateMemento<TState> capture() => StateMemento<TState>._(_state.clone());

  /// Puts back a clone of the saved state, so [memento] can be used again.
  /// The state brings its piece source and its generator with it.
  @override
  void restore(StateMemento<TState> memento) {
    _state = memento._state.clone();
  }

  @override
  void commit(TurnResult<TState, TEvent> result) {
    _state = result.state;
  }
}
