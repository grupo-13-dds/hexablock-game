import '../capabilities/i_move_counted.dart';
import '../contracts/i_clonable.dart';
import '../shared/seeded_random.dart';
import 'commands/i_command_history.dart';
import 'events/i_domain_event.dart';
import 'events/i_domain_event_listener.dart';
import 'events/match_state_changed.dart';
import 'i_game_rules.dart';
import 'i_game_engine.dart';
import 'i_game_state.dart';
import 'i_match_context.dart';
import 'i_match_timer.dart';
import 'move_counter.dart';
import 'states/i_match_state.dart';
import 'states/menu_state.dart';
import 'states/action_result.dart';
import 'states/match_action.dart';
import 'states/match_phase.dart';
import 'states/transition.dart';
import 'turn_result.dart';

part 'commands/state_memento.dart';

/// Runs one match of any variant.
///
/// It implements both of its faces: [IGameEngine] for the outer layers and
/// [IMatchContext] for its states and commands. There is no session class.
///
/// State pattern: the context. [dispatch] hands every action (start, play,
/// pause, resume, undo, redo) to the current [IMatchState] together with the
/// engine itself as the [IMatchContext]. The state returns a [Transition];
/// the engine applies it, and is the only one that ever changes the current
/// state. A transition may hand the same action over to the next state once
/// (a play, an undo or a redo goes from playing to resolving); a second
/// hand-over in a row is a [StateError]. If the handed-over step throws, the
/// engine goes back to the state it was in before the hand-over and the
/// error reaches the caller, so it is never left resolving. The engine never
/// decides which phase comes next and names none.
///
/// Command pattern: the receiver of each `MoveCommand`, through
/// [IMatchContext]. Memento pattern: the originator; [capture] and [restore]
/// save and put back the game state and the engine's only random generator.
/// It owns the move counter: only [commit] adds to it. Observer pattern: the
/// concrete subject, with its own listener list;
/// it announces `MatchStateChanged` for each new phase, before that
/// transition's own events. The engine depends only on [IGameRules], so it
/// knows no variant.
///
/// While the engine announces events, any action a listener asks for is
/// refused with a rejected [ActionResult], without a new announcement: a
/// listener that reacts to a rejection by acting again cannot start an
/// endless chain. Every listener hears every event of an action; then the
/// first exception a listener threw reaches the caller, and the match stays
/// in the phase it reached.
final class GameEngine<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements
        IGameEngine<TCell, TMove, TState>,
        IMatchContext<TCell, TMove, TState> {
  /// Creates the engine for a match that starts from [initialState]
  /// (copied), in the match state [initial], or in the menu when it is null.
  ///
  /// The engine runs a match; it does not assemble one. Its caller (the
  /// composition root: today the CLI screens, later the generic start-game
  /// use case) makes the parts from the variant's factory and hands them in.
  /// [random] is the match's only generator, and [moveCounter] and [timer]
  /// its counter and clock: the same objects the rules, the scoring policy
  /// and the initial state were made with, so a snapshot can rewind the
  /// generator and the scoring reads the moves the engine commits. The states
  /// start, pause and resume [timer] with the match. [history] keeps the
  /// moves for undo and redo; a variant without undo passes a `NoHistory`
  /// (the Null Object), so the engine never checks for one.
  GameEngine(
    this._rules,
    TState initialState, {
    required SeededRandom random,
    required MoveCounter moveCounter,
    required IMatchTimer timer,
    required ICommandHistory history,
    IMatchState<TCell, TMove, TState>? initial,
  }) : _state = initialState.clone(),
       _random = random,
       _moveCounter = moveCounter,
       _timer = timer,
       _history = history,
       _matchState = initial ?? MenuState<TCell, TMove, TState>();

  final IGameRules<TCell, TMove, TState> _rules;
  final SeededRandom _random;
  final MoveCounter _moveCounter;
  final IMatchTimer _timer;
  final ICommandHistory _history;
  TState _state;
  final List<IDomainEventListener> _listeners = [];
  IMatchState<TCell, TMove, TState> _matchState;
  int _publishing = 0;
  (Object, StackTrace)? _failure;

  /// The live state of the game, for the match states and the commands.
  @override
  TState get state => _state;

  @override
  TState copyState() => _state.clone();

  @override
  MatchPhase get phase => _matchState.phase;

  /// The moves made so far, from the engine's move counter.
  @override
  int get moves => _moveCounter.moves;

  /// The playing time so far, from the engine's timer.
  @override
  Duration get elapsed => _timer.elapsed;

  @override
  IGameRules<TCell, TMove, TState> get rules => _rules;

  @override
  ICommandHistory get history => _history;

  @override
  IMatchTimer get timer => _timer;

  @override
  IMoveCounted get moveCounter => _moveCounter;

  /// Saves a clone of the game state and a copy of the generator.
  @override
  StateMemento<TState> capture() =>
      StateMemento<TState>._(_state.clone(), _random.clone());

  /// Puts back a clone of the saved state, so [memento] can be used again,
  /// and moves the generator in place. The timer and the move counter are
  /// never touched.
  @override
  void restore(StateMemento<TState> memento) {
    _state = memento._state.clone();
    _random.restoreFrom(memento._random);
  }

  @override
  void commit(TurnResult<TState> result) {
    _state = result.state;
    _moveCounter.increment();
  }

  /// Whether an undo would be accepted now; the current phase decides.
  @override
  bool get canUndo => _matchState.allows(this, const UndoMove());

  /// Whether a redo would be accepted now; the current phase decides.
  @override
  bool get canRedo => _matchState.allows(this, const RedoMove());

  /// Hands [action] to the current state and applies the transition it
  /// returns; gives back the result of the last transition applied, so a
  /// move refused while resolving comes back refused.
  @override
  ActionResult dispatch(MatchAction<TMove> action) {
    if (_publishing > 0) {
      return const ActionResult.rejected('the match is announcing events');
    }
    try {
      final result = _apply(_matchState.handle(this, action), action);
      _throwFailure();
      return result;
    } finally {
      _failure = null;
    }
  }

  @override
  void subscribe(IDomainEventListener listener) {
    if (!_listeners.contains(listener)) _listeners.add(listener);
  }

  @override
  void unsubscribe(IDomainEventListener listener) {
    _listeners.remove(listener);
  }

  /// Applies [transition]: switches to its next state, if it names another
  /// one, and announces `MatchStateChanged` before its events. A hand-over
  /// lets the new state handle [action] once more and applies what it
  /// returns; a second hand-over in a row is a [StateError]. If that step
  /// throws, the engine goes back to the state it was in before the
  /// hand-over, announces it, and rethrows.
  ActionResult _apply(
    Transition<TCell, TMove, TState> transition,
    MatchAction<TMove> action,
  ) {
    final before = _matchState;
    final next = transition.next;
    if (next == null || identical(next, _matchState)) {
      _notify(transition.events);
    } else {
      _matchState = next;
      _notify([MatchStateChanged(next.phase), ...transition.events]);
    }
    if (!transition.handOver) return transition.result;
    final Transition<TCell, TMove, TState> handed;
    try {
      handed = _matchState.handle(this, action);
      if (handed.handOver) {
        throw StateError('An action may be handed over only once in a row.');
      }
    } catch (_) {
      if (!identical(_matchState, before)) {
        _matchState = before;
        _notify([MatchStateChanged(before.phase)]);
      }
      rethrow;
    }
    return _apply(handed, action);
  }

  /// Announces [events] in order to every listener, iterating over a copy
  /// of the listener list so a listener may subscribe or unsubscribe.
  void _notify(List<IDomainEvent> events) {
    _publishing++;
    try {
      for (final event in events) {
        for (final listener in List<IDomainEventListener>.of(_listeners)) {
          try {
            listener.onEvent(event);
          } catch (error, trace) {
            _failure ??= (error, trace);
          }
        }
      }
    } finally {
      _publishing--;
    }
  }

  void _throwFailure() {
    final failure = _failure;
    if (failure == null) return;
    _failure = null;
    Error.throwWithStackTrace(failure.$1, failure.$2);
  }
}
