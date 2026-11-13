import '../contracts/i_clonable.dart';
import 'commands/i_command_history.dart';
import 'events/i_domain_event.dart';
import 'events/i_domain_event_listener.dart';
import 'events/i_listener_error_sink.dart';
import 'events/match_state_changed.dart';
import 'events/move_rejected.dart';
import 'i_game_engine.dart';
import 'i_game_rules.dart';
import 'i_game_state.dart';
import 'i_match_context.dart';
import 'i_match_timer.dart';
import 'i_move_counter.dart';
import 'action_result.dart';
import 'states/i_match_state.dart';
import 'states/match_phase.dart';
import 'turn_result.dart';

part 'commands/state_memento.dart';

/// Runs one match of any variant.
///
/// It implements both of its faces: [IGameEngine] for the outer layers and
/// [IMatchContext] for its states and commands.
///
/// State pattern: the context. Each request ([start], [pause], [resume],
/// [play], [undo], [redo]) goes to the method of the same name of the
/// current [IMatchState], with the engine itself as the [IMatchContext]. The
/// state accepts or refuses it for its phase and changes the match directly:
/// [transitionTo] makes another state current, and [reject] refuses the
/// request. The engine never decides which phase comes next; it only resumes
/// or pauses the clock as the entered state's `clockRuns` says.
///
/// Command pattern: the receiver of each `MoveCommand`, through
/// [IMatchContext]. Memento pattern: the originator; [capture] and [restore]
/// save and put back the game state, which holds the match's piece source
/// and random generator. Only [commit] adds to the move count. Observer
/// pattern: the concrete subject, with its own listener list; it announces
/// `MatchStateChanged` for each new phase, before that transition's own
/// events, and `MoveRejected` for each refusal. The engine depends only on
/// [IGameRules], so it knows no variant.
///
/// While the engine announces events, any request a listener makes is
/// refused with a rejected [ActionResult], without a new announcement: a
/// listener that reacts to a rejection by acting again cannot start an
/// endless chain. Every listener hears every event of a request. An error a
/// listener throws goes to the [IListenerErrorSink] the engine was created
/// with and nowhere else: the request returns what the state decided, and
/// the match stays in the phase it reached. If the sink itself throws, the
/// request is still announced to the end and keeps its effects; then the
/// request throws the sink's first error.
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
  /// The engine runs a match; it does not assemble one. Its caller (today
  /// the CLI's helper, later the generic start-game use case) makes the
  /// parts from the variant's factory and hands them in. [moveCounter] and
  /// [timer] are the match's count and clock, injected through their
  /// interfaces (Dependency Inversion), so a test can pass fakes. They must
  /// be the same objects the scoring policy and the rules read, so the
  /// scoring rates the moves this engine commits; the caller keeps that
  /// true, because it creates both and passes them to the factory too. Only
  /// the engine changes them: [commit] adds each accepted move, and
  /// [transitionTo] resumes or pauses [timer] as the entered state's
  /// `clockRuns` says. [history] keeps the moves for undo and redo; a variant
  /// without undo passes a `NoHistory` (the Null Object), so the engine never
  /// checks for one. [listenerErrors] takes every error a listener throws.
  GameEngine(
    this._rules,
    TState initialState, {
    required IMoveCounter moveCounter,
    required IMatchTimer timer,
    required ICommandHistory history,
    required IListenerErrorSink listenerErrors,
    required IMatchState<TCell, TMove, TState> initial,
  }) : _state = initialState.clone(),
       _moveCounter = moveCounter,
       _timer = timer,
       _history = history,
       _listenerErrors = listenerErrors,
       _matchState = initial;

  final IGameRules<TCell, TMove, TState> _rules;
  final IMoveCounter _moveCounter;
  final IMatchTimer _timer;
  final ICommandHistory _history;
  final IListenerErrorSink _listenerErrors;
  TState _state;
  IMatchState<TCell, TMove, TState> _matchState;
  final List<IDomainEventListener> _listeners = [];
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

  /// Saves a clone of the game state.
  @override
  StateMemento<TState> capture() => StateMemento<TState>._(_state.clone());

  /// Puts back a clone of the saved state, so [memento] can be used again.
  /// The state brings its piece source and its generator with it. The timer
  /// and the move counter are never touched.
  @override
  void restore(StateMemento<TState> memento) {
    _state = memento._state.clone();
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

  @override
  ActionResult start() => _request(() => _matchState.start(this));

  @override
  ActionResult pause() => _request(() => _matchState.pause(this));

  @override
  ActionResult resume() => _request(() => _matchState.resume(this));

  @override
  ActionResult play(TMove move) => _request(() => _matchState.play(this, move));

  @override
  ActionResult undo() => _request(() => _matchState.undo(this));

  @override
  ActionResult redo() => _request(() => _matchState.redo(this));

  @override
  void subscribe(IDomainEventListener listener) {
    if (!_listeners.contains(listener)) _listeners.add(listener);
  }

  @override
  void unsubscribe(IDomainEventListener listener) {
    _listeners.remove(listener);
  }

  /// Announces [events] while the state being left is still current, then
  /// resumes the clock if it runs in [next] and pauses it otherwise, makes
  /// [next] the current state and announces it last.
  @override
  ActionResult transitionTo(
    IMatchState<TCell, TMove, TState> next, {
    List<IDomainEvent> events = const [],
  }) {
    _notify(events);
    next.clockRuns ? _timer.resume() : _timer.pause();
    _matchState = next;
    _notify([MatchStateChanged(next.phase)]);
    return const ActionResult.accepted();
  }

  @override
  ActionResult reject(String reason) {
    _notify([MoveRejected(reason)]);
    return ActionResult.rejected(reason);
  }

  /// Runs one request the current state [handles], unless the engine is
  /// announcing events, and gives back what the state decided.
  ///
  /// Throws the first error the listener error sink threw during the
  /// request, once the state has finished and every event was announced.
  ActionResult _request(ActionResult Function() handles) {
    if (_publishing > 0) {
      return const ActionResult.rejected('the match is announcing events');
    }
    _sinkFailures.clear();
    final result = handles();
    _throwSinkFailure();
    return result;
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

  /// Throws the first error the sink threw during the request, with its own
  /// stack trace; does nothing when the sink never threw.
  void _throwSinkFailure() {
    if (_sinkFailures.isEmpty) return;
    final first = _sinkFailures.first;
    _sinkFailures.clear();
    Error.throwWithStackTrace(first.error, first.trace);
  }
}

/// An error the listener error sink threw, kept until the request that
/// caused it has been announced to the end.
final class _SinkFailure {
  const _SinkFailure(this.error, this.trace);

  final Object error;
  final StackTrace trace;
}
