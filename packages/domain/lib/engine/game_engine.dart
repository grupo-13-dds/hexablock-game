import '../contracts/i_clonable.dart';
import 'commands/i_command_history.dart';
import 'events/i_domain_event.dart';
import 'events/i_domain_event_listener.dart';
import 'events/i_listener_error_sink.dart';
import 'events/match_state_changed.dart';
import 'events/move_rejected.dart';
import 'i_game_rules.dart';
import 'i_game_engine.dart';
import 'i_game_state.dart';
import 'i_match_context.dart';
import 'i_match_timer.dart';
import 'i_move_counter.dart';
import 'i_restorable_random.dart';
import 'states/i_match_state.dart';
import 'states/action_result.dart';
import 'states/match_actions.dart';
import 'states/match_phase.dart';
import 'turn_result.dart';

part 'commands/state_memento.dart';

/// Runs one match of any variant.
///
/// It implements both of its faces: [IGameEngine] for the outer layers and
/// [IMatchContext] for its states and commands. There is no session class.
///
/// State pattern: the context. [dispatch] hands every action (start, play,
/// pause, resume, undo, redo) to the current [IMatchState] together with the
/// engine itself as the [IMatchContext]. The state changes the match
/// directly: [transitionTo] makes another state current, and [reject]
/// refuses the action. The engine never decides which phase comes next; it
/// only resumes or pauses the clock as the entered state's `clockRuns` says.
///
/// Command pattern: the receiver of each `MoveCommand`, through
/// [IMatchContext]. Memento pattern: the originator; [capture] and [restore]
/// save and put back the game state and the engine's only random generator.
/// It owns the move counter: only [commit] adds to it. Observer pattern: the
/// concrete subject, with its own listener list;
/// it announces `MatchStateChanged` for each new phase, before that
/// transition's own events, and `MoveRejected` for each refusal. The engine depends only on [IGameRules], so it
/// knows no variant.
///
/// While the engine announces events, any action a listener asks for is
/// refused with a rejected [ActionResult], without a new announcement: a
/// listener that reacts to a rejection by acting again cannot start an
/// endless chain. Every listener hears every event of an action. An error a
/// listener throws goes to the [IListenerErrorSink] the engine was created
/// with and nowhere else: the action returns what the state decided, and
/// the match stays in the phase it reached. If the sink itself throws, the
/// action is still announced to the end and keeps its effects; then
/// [dispatch] throws the sink's first error.
final class GameEngine<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements
        IGameEngine<TCell, TMove, TState>,
        IMatchContext<TCell, TMove, TState> {
  /// Creates the engine for a match that starts from [initialState]
  /// (copied), in the match state [initial]. A match normally starts in
  /// `MenuState`; the caller passes it, so the engine names no concrete state.
  ///
  /// The engine runs a match; it does not assemble one. Its caller (the
  /// composition root: today the CLI screens, later the generic start-game
  /// use case) makes the parts from the variant's factory and hands them in.
  /// [random] is the match's only generator, and [moveCounter] and [timer]
  /// its counter and clock: the same objects the rules, the scoring policy
  /// and the initial state were made with, so a snapshot can rewind the
  /// generator and the scoring reads the moves the engine commits. Only the
  /// engine controls them: [commit] adds each accepted move, and
  /// [transitionTo] resumes or pauses [timer] as the entered state's
  /// `clockRuns` says. [history] keeps the
  /// moves for undo and redo; a variant without undo passes a `NoHistory`
  /// (the Null Object), so the engine never checks for one. [listenerErrors]
  /// takes every error a listener throws.
  GameEngine(
    this._rules,
    TState initialState, {
    required IRestorableRandom random,
    required IMoveCounter moveCounter,
    required IMatchTimer timer,
    required ICommandHistory history,
    required IListenerErrorSink listenerErrors,
    required IMatchState<TCell, TMove, TState> initial,
  }) : _state = initialState.clone(),
       _random = random,
       _moveCounter = moveCounter,
       _timer = timer,
       _history = history,
       _listenerErrors = listenerErrors,
       _matchState = initial;

  final IGameRules<TCell, TMove, TState> _rules;
  final IRestorableRandom _random;
  final IMoveCounter _moveCounter;
  final IMatchTimer _timer;
  final ICommandHistory _history;
  final IListenerErrorSink _listenerErrors;
  TState _state;
  final List<IDomainEventListener> _listeners = [];
  IMatchState<TCell, TMove, TState> _matchState;
  int _publishing = 0;
  final List<_SinkFailure> _sinkFailures = [];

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

  /// Saves a clone of the game state and the generator's position.
  @override
  StateMemento<TState> capture() =>
      StateMemento<TState>._(_state.clone(), _random.position);

  /// Puts back a clone of the saved state, so [memento] can be used again,
  /// and moves the generator back in place. The timer and the move counter are
  /// never touched.
  @override
  void restore(StateMemento<TState> memento) {
    _state = memento._state.clone();
    _random.moveTo(memento._randomPosition);
  }

  @override
  void commit(TurnResult<TState> result) {
    _state = result.state;
    _moveCounter.increment();
  }

  /// Whether the history has a move to take back.
  @override
  bool get canUndo => _history.canUndo;

  /// Whether the history has a taken-back move to put back.
  @override
  bool get canRedo => _history.canRedo;

  /// Hands [action] to the current state and gives back what it decided.
  ///
  /// Throws the first error the listener error sink threw during the
  /// action, once the state has finished and every event was announced.
  @override
  ActionResult dispatch(IMatchAction<TMove> action) {
    if (_publishing > 0) {
      return const ActionResult.rejected('the match is announcing events');
    }
    _sinkFailures.clear();
    final result = _matchState.handle(this, action);
    _throwSinkFailure();
    return result;
  }

  @override
  void subscribe(IDomainEventListener listener) {
    if (!_listeners.contains(listener)) _listeners.add(listener);
  }

  @override
  void unsubscribe(IDomainEventListener listener) {
    _listeners.remove(listener);
  }

  /// Resumes the clock if it runs in [next] and pauses it otherwise, makes
  /// [next] the current state and announces it before [events].
  @override
  ActionResult transitionTo(
    IMatchState<TCell, TMove, TState> next, {
    List<IDomainEvent> events = const [],
  }) {
    next.clockRuns ? _timer.resume() : _timer.pause();
    _matchState = next;
    _notify([MatchStateChanged(next.phase), ...events]);
    return const ActionResult.accepted();
  }

  @override
  ActionResult reject(String reason) {
    _notify([MoveRejected(reason)]);
    return ActionResult.rejected(reason);
  }

  /// Announces [events] in order to every listener, iterating over a copy
  /// of the listener list so a listener may subscribe or unsubscribe. An
  /// error a listener throws is reported and the announcement goes on.
  void _notify(List<IDomainEvent> events) {
    _publishing++;
    try {
      for (final event in events) {
        for (final listener in List<IDomainEventListener>.of(_listeners)) {
          try {
            listener.onEvent(event);
          } catch (error, trace) {
            _report(error, trace, event);
          }
        }
      }
    } finally {
      _publishing--;
    }
  }

  /// Hands a listener's [error] to the sink. A sink that throws does not
  /// stop the announcement: its error is kept for [_throwSinkFailure].
  void _report(Object error, StackTrace trace, IDomainEvent event) {
    try {
      _listenerErrors.report(error, trace, event);
    } catch (sinkError, sinkTrace) {
      _sinkFailures.add(_SinkFailure(sinkError, sinkTrace));
    }
  }

  /// Throws the first error the sink threw during the action, with its own
  /// stack trace; does nothing when the sink never threw.
  void _throwSinkFailure() {
    if (_sinkFailures.isEmpty) return;
    final first = _sinkFailures.first;
    _sinkFailures.clear();
    Error.throwWithStackTrace(first.error, first.trace);
  }
}

/// An error the listener error sink threw, kept until the action that
/// caused it has been announced to the end.
final class _SinkFailure {
  const _SinkFailure(this.error, this.trace);

  final Object error;
  final StackTrace trace;
}
