import '../capabilities/i_undoable.dart';
import '../contracts/i_clonable.dart';
import 'action_result.dart';
import 'commands/i_command_history.dart';
import 'commands/i_history_record.dart';
import 'commands/move_command.dart';
import 'events/i_domain_event.dart';
import 'events/i_domain_event_listener.dart';
import 'events/listener_failed.dart';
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

/// One match of a variant with undo (Fit, Merge).
///
/// It implements three faces: [IGameSession] for the outer layers,
/// [IUndoable] for the outer layers that offer undo, and [IMatchContext] for
/// its match states. `GameSession` is the session without undo; the match
/// code below is written in both on purpose (no shared class, no wrapper),
/// so each one reads on its own. This one adds the history: [playTurn]
/// records each accepted move, and [undo] and [redo] are requests like the
/// others.
///
/// Ownership: the session owns the match (the current phase, the
/// listeners, the clock, the move count and the history); the
/// [IGameEngine] it holds owns the board. It holds the history's wide view,
/// [IHistoryRecord], to record moves, and hands its states only the narrow
/// [ICommandHistory].
///
/// State pattern: the context. Each request ([start], [pause], [resume],
/// [play], [undo], [redo]) goes to the method of the same name of the
/// current [IMatchState], with the session itself as the [IMatchContext];
/// [undo] and [redo] also hand the state the history, which no other code
/// can reach. The state accepts or refuses the request for its phase and
/// changes the match directly: [transitionTo] makes another state current,
/// and [reject] refuses the request. The session never decides which phase
/// comes next; it only resumes or pauses the clock as the entered state's
/// `clockRuns` says.
///
/// Observer pattern: the concrete subject, with its own listener list; it
/// announces `MatchStateChanged` for each new phase, after that
/// transition's own events, and `MoveRejected` for each refusal. Command
/// pattern: the invoker; [playTurn] runs each move as a `MoveCommand` on the
/// engine, and the history keeps the ones that took effect.
///
/// While the session announces events, any request a listener makes is
/// refused with a rejected [ActionResult], without a new announcement: a
/// listener that reacts to a rejection by acting again cannot start an
/// endless chain. Every listener hears every event of a request. An error a
/// listener throws doesn't stop the request or the other listeners: the
/// session keeps it and, once the request's own events are announced,
/// announces a `ListenerFailed` with the error and the event it was thrown
/// on, so a listener in the outer layers (a logger) can report it. The
/// request returns what the state decided, and the match stays in the phase
/// it reached.
final class UndoableGameSession<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>,
  TEvent extends IDomainEvent
>
    implements
        IGameSession<TCell, TMove, TState, TEvent>,
        IUndoable,
        IMatchContext<TCell, TMove, TState> {
  /// Creates the session of a match played on [_engine], in the match state
  /// [initial], keeping its moves in [history]. A match normally starts in
  /// `MenuState`; the caller passes it, so the session names no concrete
  /// state.
  ///
  /// The session runs a match; it does not assemble one. Today the tests
  /// assemble one, and later the application layer's `StartGameUseCase`
  /// will: it makes the parts from the variant's factory, which creates the
  /// session and chooses its history (Fit keeps every move, Merge one).
  /// [moveCounter] and [timer] are the match's count and clock, injected
  /// through their interfaces (Dependency Inversion), so a test can pass
  /// fakes. They must be the same objects the scoring policy and the rules
  /// read, so the scoring rates the moves this session counts; the caller
  /// keeps that true, because it creates both and passes them to the
  /// factory too. Only the session changes them: [playTurn] adds each
  /// accepted move, and [transitionTo] resumes or pauses [timer] as the
  /// entered state's `clockRuns` says. Undo and redo never change either
  /// (FIT-10, FIT-11).
  UndoableGameSession(
    this._engine,
    IMatchState<TCell, TMove, TState> initial, {
    required IMoveCounter moveCounter,
    required IMatchTimer timer,
    required IHistoryRecord<MoveCommand<TCell, TMove, TState, TEvent>> history,
  }) : _current = initial,
       _moveCounter = moveCounter,
       _timer = timer,
       _history = history;

  final IGameEngine<TCell, TMove, TState, TEvent> _engine;
  final IMoveCounter _moveCounter;
  final IMatchTimer _timer;
  final IHistoryRecord<MoveCommand<TCell, TMove, TState, TEvent>> _history;
  IMatchState<TCell, TMove, TState> _current;
  final List<IDomainEventListener> _listeners = [];
  int _publishing = 0;
  final List<ListenerFailed> _failures = [];

  /// The live state of the game, from the engine, for the match states.
  @override
  TState get state => _engine.state;

  @override
  TState copyState() => _engine.copyState();

  @override
  IGameRules<TCell, TMove, TState, TEvent> get rules => _engine.rules;

  @override
  MatchPhase get phase => _current.phase;

  /// The moves made so far, from the session's move counter.
  @override
  int get moves => _moveCounter.moves;

  /// The playing time so far, from the session's timer.
  @override
  Duration get elapsed => _timer.elapsed;

  /// The history this session records its moves in, for the saved match.
  ///
  /// Only `main` reads it, to hand it to the code that saves and reopens a
  /// match (`MatchRecorder`); no use case, adapter or match state does, so
  /// the session's other faces stay as narrow as they were (the README's
  /// Interface Segregation trade-off). The match states still get only the
  /// narrow [ICommandHistory].
  IHistoryRecord<MoveCommand<TCell, TMove, TState, TEvent>> get history =>
      _history;

  /// Whether the history has a move to take back.
  @override
  bool get canUndo => _history.canUndo;

  /// Whether the history has a taken-back move to put back.
  @override
  bool get canRedo => _history.canRedo;

  /// Runs [move] as a `MoveCommand` on the engine. When it was accepted, the
  /// move is counted and the command is recorded in the history, both
  /// before the caller announces any of the turn's events; a refused move is
  /// neither counted nor kept.
  @override
  TurnResult<TState, TEvent> playTurn(TMove move) {
    final command = MoveCommand<TCell, TMove, TState, TEvent>(_engine, move);
    final result = command.execute();
    if (result.accepted) {
      _moveCounter.increment();
      _history.record(command);
    }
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
  ActionResult undo() => _request(() => _current.undo(this, _history));

  @override
  ActionResult redo() => _request(() => _current.redo(this, _history));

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
  /// announcing events, and gives back what the state decided. Then it
  /// announces a [ListenerFailed] for each error a listener threw during the
  /// request, even when the state threw.
  ActionResult _request(ActionResult Function() handles) {
    if (_publishing > 0) {
      return const ActionResult.rejected('the match is announcing events');
    }
    try {
      return handles();
    } finally {
      _announceFailures();
    }
  }

  /// Announces [events] in order to every listener, iterating over a copy
  /// of the listener list so a listener may subscribe or unsubscribe. An
  /// error a listener throws is kept as a [ListenerFailed], and the
  /// announcement goes on.
  void _notify(List<IDomainEvent> events) {
    _publishing++;
    try {
      for (final event in events) {
        for (final listener in List<IDomainEventListener>.of(_listeners)) {
          try {
            listener.onEvent(event);
          } catch (error, trace) {
            _failures.add(ListenerFailed(error, trace, event));
          }
        }
      }
    } finally {
      _publishing--;
    }
  }

  /// Announces the failures kept during the request, after its own events,
  /// to every listener. An error a listener throws while hearing a failure
  /// is dropped, not announced again, so a failing listener cannot start an
  /// endless chain.
  void _announceFailures() {
    if (_failures.isEmpty) return;
    final failures = List<ListenerFailed>.of(_failures);
    _failures.clear();
    _publishing++;
    try {
      for (final failure in failures) {
        for (final listener in List<IDomainEventListener>.of(_listeners)) {
          try {
            listener.onEvent(failure);
          } catch (_) {
            // Dropped: a failure while hearing a failure is not announced.
          }
        }
      }
    } finally {
      _publishing--;
    }
  }
}
