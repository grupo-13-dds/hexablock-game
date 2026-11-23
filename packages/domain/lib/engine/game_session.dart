import '../contracts/i_clonable.dart';
import 'action_result.dart';
import 'commands/move_command.dart';
import 'events/i_domain_event.dart';
import 'events/i_domain_event_listener.dart';
import 'events/i_listener_error_sink.dart';
import 'events/match_state_changed.dart';
import 'events/move_rejected.dart';
import 'i_game_engine.dart';
import 'i_game_rules.dart';
import 'i_game_session.dart';
import 'i_game_state.dart';
import 'i_match_context.dart';
import 'i_match_timer.dart';
import 'i_move_counter.dart';
import 'states/i_match_state.dart';
import 'states/match_phase.dart';
import 'turn_result.dart';

/// One match of a variant without undo (Lines, LIN-10).
///
/// It implements both of its faces: [IGameSession] for the outer layers and
/// [IMatchContext] for its match states. It is not `IUndoable`: a Lines
/// match has no undo or redo request at all. `UndoableGameSession` is the
/// session with undo; the match code below is written in both on purpose
/// (no shared class, no wrapper), so each one reads on its own.
///
/// Ownership: the session owns the match (the current phase, the
/// listeners, the clock and the move count); the [IGameEngine] it holds owns
/// the board.
///
/// State pattern: the context. Each request ([start], [pause], [resume],
/// [play]) goes to the method of the same name of the current
/// [IMatchState], with the session itself as the [IMatchContext]. The state
/// accepts or refuses it for its phase and changes the match directly:
/// [transitionTo] makes another state current, and [reject] refuses the
/// request. The session never decides which phase comes next; it only
/// resumes or pauses the clock as the entered state's `clockRuns` says.
///
/// Observer pattern: the concrete subject, with its own listener list; it
/// announces `MatchStateChanged` for each new phase, after that
/// transition's own events, and `MoveRejected` for each refusal. Command
/// pattern: the invoker; [playTurn] runs each move as a `MoveCommand` on the
/// engine and counts it when it was accepted.
///
/// While the session announces events, any request a listener makes is
/// refused with a rejected [ActionResult], without a new announcement: a
/// listener that reacts to a rejection by acting again cannot start an
/// endless chain. Every listener hears every event of a request. An error a
/// listener throws goes to the [IListenerErrorSink] the session was created
/// with and nowhere else: the request returns what the state decided, and
/// the match stays in the phase it reached. If the sink itself throws, the
/// request is still announced to the end and keeps its effects; then the
/// request throws the sink's first error.
final class GameSession<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements
        IGameSession<TCell, TMove, TState>,
        IMatchContext<TCell, TMove, TState> {
  /// Creates the session of a match played on [_engine], in the match state
  /// [initial]. A match normally starts in `MenuState`; the caller passes
  /// it, so the session names no concrete state.
  ///
  /// The session runs a match; it does not assemble one. Today the tests
  /// assemble one, and later the application layer's `StartGameUseCase`
  /// will: it makes the parts from the variant's factory, which creates the
  /// session. [moveCounter] and [timer] are the match's count and clock,
  /// injected through their interfaces (Dependency Inversion), so a test can
  /// pass fakes. They must be the same objects the scoring policy and the
  /// rules read, so the scoring rates the moves this session counts; the
  /// caller keeps that true, because it creates both and passes them to the
  /// factory too. Only the session changes them: [playTurn] adds each
  /// accepted move, and [transitionTo] resumes or pauses [timer] as the
  /// entered state's `clockRuns` says. [listenerErrors] takes every error a
  /// listener throws.
  GameSession(
    this._engine,
    IMatchState<TCell, TMove, TState> initial, {
    required IMoveCounter moveCounter,
    required IMatchTimer timer,
    required IListenerErrorSink listenerErrors,
  }) : _current = initial,
       _moveCounter = moveCounter,
       _timer = timer,
       _listenerErrors = listenerErrors;

  final IGameEngine<TCell, TMove, TState> _engine;
  final IMoveCounter _moveCounter;
  final IMatchTimer _timer;
  final IListenerErrorSink _listenerErrors;
  IMatchState<TCell, TMove, TState> _current;
  final List<IDomainEventListener> _listeners = [];
  int _publishing = 0;
  final List<_SinkFailure> _sinkFailures = [];

  /// The live state of the game, from the engine, for the match states.
  @override
  TState get state => _engine.state;

  @override
  TState copyState() => _engine.copyState();

  @override
  IGameRules<TCell, TMove, TState> get rules => _engine.rules;

  @override
  MatchPhase get phase => _current.phase;

  /// The moves made so far, from the session's move counter.
  @override
  int get moves => _moveCounter.moves;

  /// The playing time so far, from the session's timer.
  @override
  Duration get elapsed => _timer.elapsed;

  /// Runs [move] as a `MoveCommand` on the engine and counts it when it was
  /// accepted. Nothing keeps the command: this match has no undo.
  @override
  TurnResult<TState> playTurn(TMove move) {
    final result = MoveCommand<TCell, TMove, TState>(_engine, move).execute();
    if (result.accepted) _moveCounter.increment();
    return result;
  }

  @override
  ActionResult start() => _request(() => _current.start(this));

  @override
  ActionResult pause() => _request(() => _current.pause(this));

  @override
  ActionResult resume() => _request(() => _current.resume(this));

  @override
  ActionResult play(TMove move) => _request(() => _current.play(this, move));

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
    _current = next;
    _notify([MatchStateChanged(next.phase)]);
    return const ActionResult.accepted();
  }

  @override
  ActionResult reject(String reason) {
    _notify([MoveRejected(reason)]);
    return ActionResult.rejected(reason);
  }

  /// Runs one request the current state [handles], unless the session is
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
