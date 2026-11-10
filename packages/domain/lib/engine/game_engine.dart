import '../capabilities/i_move_counted.dart';
import '../capabilities/i_undoable.dart';
import '../contracts/i_clonable.dart';
import '../shared/seeded_random.dart';
import 'commands/i_command_history.dart';
import 'commands/move_command.dart';
import 'events/i_domain_event.dart';
import 'events/i_domain_event_listener.dart';
import 'events/i_domain_event_publisher.dart';
import 'events/match_state_changed.dart';
import 'i_game_rules.dart';
import 'i_game_state.dart';
import 'i_match_context.dart';
import 'i_match_timer.dart';
import 'move_counter.dart';
import 'states/i_match_state.dart';
import 'states/i_state_transition.dart';
import 'turn_result.dart';

part 'commands/state_memento.dart';

/// Runs one match of any variant.
///
/// State pattern: the context. Every request (start, play, pause, resume,
/// undo, redo) goes to the current [IMatchState] together with an
/// [IStateTransition], the engine itself as the [IMatchContext] and, for a
/// play, the move wrapped in a [MoveCommand]. The state does
/// the work and sets the next phase through [IStateTransition.changeState];
/// the engine never decides which phase comes next and names none. It
/// implements the transition in a private object it gives only to its
/// states, so changing the phase is not part of its public API. Command
/// pattern: the client, which wraps each move in a [MoveCommand] whose
/// receiver is the engine, seen as an [IMatchContext]. Memento pattern: the
/// originator; [capture] and [restore] save and put back the game state and
/// the engine's only random generator. It owns the move counter: only
/// [commit] adds to it. Observer pattern: the subject
/// ([IDomainEventPublisher]); the transition is the only place that announces
/// anything. The engine depends only on [IGameRules], so it knows no variant.
///
/// While the engine announces events, any request a listener makes is refused
/// by returning false, without a new announcement: a listener that reacts to
/// a rejection by acting again cannot start an endless chain. Every listener
/// hears every event of a request; then the first exception a listener threw
/// reaches the caller of the request, and the match stays in the phase it
/// reached.
final class GameEngine<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements
        IDomainEventPublisher,
        IUndoable,
        IMatchContext<TCell, TMove, TState> {
  /// Creates the engine for a match that starts from [initialState] (copied)
  /// in the match state [initial].
  ///
  /// [random] is the match's only generator, and [moveCounter] and [timer]
  /// its counter and clock: the same objects the rules, the scoring policy
  /// and the initial state were made with, so a snapshot can rewind the
  /// generator and the stars read the moves the engine commits. The states
  /// start, pause and resume [timer] with the match. With a [history] the
  /// match supports undo and redo.
  GameEngine(
    this._rules,
    TState initialState, {
    required IMatchState<TCell, TMove, TState> initial,
    required SeededRandom random,
    required MoveCounter moveCounter,
    required IMatchTimer timer,
    ICommandHistory? history,
  }) : _state = initialState.clone(),
       _matchState = initial,
       _random = random,
       _moveCounter = moveCounter,
       _timer = timer,
       _history = history;

  final IGameRules<TCell, TMove, TState> _rules;
  final SeededRandom _random;
  final MoveCounter _moveCounter;
  final IMatchTimer _timer;
  final ICommandHistory? _history;
  final List<IDomainEventListener> _listeners = [];
  TState _state;
  IMatchState<TCell, TMove, TState> _matchState;
  late final IStateTransition<TCell, TMove, TState> _transition =
      _Transition<TCell, TMove, TState>(this);
  int _publishing = 0;
  (Object, StackTrace)? _failure;

  /// The live state of the game, for the match states and the commands.
  @override
  TState get state => _state;

  /// A copy of the current state of the game: changing it changes nothing.
  TState copyState() => _state.clone();

  @override
  IGameRules<TCell, TMove, TState> get rules => _rules;

  @override
  ICommandHistory? get history => _history;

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

  /// The current phase of the match.
  IMatchState<TCell, TMove, TState> get matchState => _matchState;

  /// The undo and redo capability, or null when the game has no history.
  IUndoable? get undoable => _history == null ? null : this;

  /// Whether an undo would be accepted now; the current phase decides.
  @override
  bool get canUndo => _matchState.canUndo(_history);

  /// Whether a redo would be accepted now; the current phase decides.
  @override
  bool get canRedo => _matchState.canRedo(_history);

  /// Starts the match.
  void start() => _request(() => _matchState.start(_transition, this));

  /// Plays [move]; returns whether it was played.
  bool play(TMove move) => _request(
    () => _matchState.play(
      _transition,
      MoveCommand<TCell, TMove, TState>(this, move),
      this,
    ),
  );

  /// Pauses the match.
  void pause() => _request(() => _matchState.pause(_transition, this));

  /// Resumes a paused match.
  void resume() => _request(() => _matchState.resume(_transition, this));

  /// Takes the last move back; returns whether anything was undone.
  @override
  bool undo() => _request(() => _matchState.undo(_transition, this));

  /// Plays the last taken-back move again; returns whether it was played.
  @override
  bool redo() => _request(() => _matchState.redo(_transition, this));

  void _changeState(
    IMatchState<TCell, TMove, TState> next,
    List<IDomainEvent> events,
  ) {
    if (identical(next, _matchState)) {
      _deliver(events);
      return;
    }
    _matchState = next;
    _deliver([MatchStateChanged(next.name), ...events]);
  }

  @override
  void subscribe(IDomainEventListener listener) {
    if (!_listeners.contains(listener)) _listeners.add(listener);
  }

  @override
  void unsubscribe(IDomainEventListener listener) {
    _listeners.remove(listener);
  }

  bool _request(bool Function() request) {
    if (_publishing > 0) return false;
    try {
      final done = request();
      _throwFailure();
      return done;
    } finally {
      _failure = null;
    }
  }

  void _deliver(List<IDomainEvent> events) {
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

/// The engine's private side that its match states talk through.
final class _Transition<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IStateTransition<TCell, TMove, TState> {
  _Transition(this._engine);

  final GameEngine<TCell, TMove, TState> _engine;

  @override
  void changeState(
    IMatchState<TCell, TMove, TState> next, [
    List<IDomainEvent> events = const [],
  ]) => _engine._changeState(next, events);
}
