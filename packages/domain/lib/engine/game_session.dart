import '../contracts/i_clonable.dart';
import 'action_result.dart';
import 'commands/move_command.dart';
import 'events/i_domain_event.dart';
import 'events/i_match_event.dart';
import 'events/i_observer.dart';
import 'events/listener_failed.dart';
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
/// observers, the clock and the move count); the [IGameEngine] it holds owns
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
/// Observer pattern: the concrete subject, with its own observer lists, one
/// per channel of `IObservable`. [playTurn] announces an accepted move's own
/// events on the turn channel as soon as the move is committed; the match
/// states' transitions announce theirs on the match channel, and [reject]
/// announces `MoveRejected` there. Command
/// pattern: the invoker; [playTurn] runs each move as a `MoveCommand` on the
/// engine and counts it when it was accepted.
///
/// While the session announces events, any request an observer makes is
/// refused with a rejected [ActionResult], without a new announcement: an
/// observer that reacts to a rejection by acting again cannot start an
/// endless chain. Every observer of a channel hears every event of a request
/// on it. An error an observer throws doesn't stop the request or the other
/// observers: the session keeps it and, once the request's own events are
/// announced, announces a `ListenerFailed` with the error and the event it
/// was thrown on, on the failure channel, so an observer in the outer layers
/// (a logger) can report it. The
/// request returns what the state decided, and the match stays in the phase
/// it reached.
final class GameSession<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>,
  TEvent extends IDomainEvent
>
    implements
        IGameSession<TCell, TMove, TState, TEvent>,
        IMatchContext<TCell, TMove, TState> {
  /// Creates the session of a match played on [_engine], in the match state
  /// [initial]. A match normally starts in `MenuState`; the caller passes
  /// it, so the session names no concrete state.
  ///
  /// The session runs a match; it does not assemble one. The application
  /// layer's `StartGameUseCase` assembles a new one and `SavedMatchConverter`
  /// a reopened one: both make the parts from the variant's factory, which
  /// creates the session. [moveCounter] and [timer] are the match's count
  /// and clock, injected through their interfaces (Dependency Inversion), so
  /// a test can pass fakes. They must be the same objects the scoring policy
  /// and the rules read, so the scoring rates the moves this session counts;
  /// the caller keeps that true, because it creates both and passes them to
  /// the factory too. Only the session changes them: [playTurn] adds each
  /// accepted move, and [transitionTo] resumes or pauses [timer] as the
  /// entered state's `clockRuns` says.
  GameSession(
    this._engine,
    IMatchState<TCell, TMove, TState> initial, {
    required IMoveCounter moveCounter,
    required IMatchTimer timer,
  }) : _current = initial,
       _moveCounter = moveCounter,
       _timer = timer;

  final IGameEngine<TCell, TMove, TState, TEvent> _engine;
  final IMoveCounter _moveCounter;
  final IMatchTimer _timer;
  IMatchState<TCell, TMove, TState> _current;
  final List<IObserver<TEvent>> _turnObservers = [];
  final List<IObserver<IMatchEvent>> _matchObservers = [];
  final List<IObserver<ListenerFailed>> _failureObservers = [];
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

  /// Runs [move] as a `MoveCommand` on the engine. When it was accepted, the
  /// move is counted and then its own events are announced on the turn
  /// channel. Nothing keeps the command: this match has no undo.
  @override
  TurnResult<TState, TEvent> playTurn(TMove move) {
    final result = MoveCommand<TCell, TMove, TState, TEvent>(
      _engine,
      move,
    ).execute();
    if (result.accepted) {
      _moveCounter.increment();
      _notifyTurn(result.events);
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
  void subscribeTurns(IObserver<TEvent> observer) {
    if (!_turnObservers.contains(observer)) _turnObservers.add(observer);
  }

  @override
  void unsubscribeTurns(IObserver<TEvent> observer) {
    _turnObservers.remove(observer);
  }

  @override
  void subscribeMatch(IObserver<IMatchEvent> observer) {
    if (!_matchObservers.contains(observer)) _matchObservers.add(observer);
  }

  @override
  void unsubscribeMatch(IObserver<IMatchEvent> observer) {
    _matchObservers.remove(observer);
  }

  @override
  void subscribeFailures(IObserver<ListenerFailed> observer) {
    if (!_failureObservers.contains(observer)) _failureObservers.add(observer);
  }

  @override
  void unsubscribeFailures(IObserver<ListenerFailed> observer) {
    _failureObservers.remove(observer);
  }

  /// Announces [events] on the match channel while the state being left is
  /// still current, then resumes the clock if it runs in [next] and pauses
  /// it otherwise, and makes [next] the current state.
  @override
  ActionResult transitionTo(
    IMatchState<TCell, TMove, TState> next, {
    List<IMatchEvent> events = const [],
  }) {
    _notifyMatch(events);
    next.clockRuns ? _timer.resume() : _timer.pause();
    _current = next;
    return const ActionResult.accepted();
  }

  @override
  ActionResult reject(String reason) {
    _notifyMatch([MoveRejected(reason)]);
    return ActionResult.rejected(reason);
  }

  /// Runs one request the current state [handles], unless the session is
  /// announcing events, and gives back what the state decided. Then it
  /// announces a [ListenerFailed] for each error an observer threw during
  /// the request, even when the state threw.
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

  /// Announces a move's [events] in order to every turn observer, iterating
  /// over a copy of the list so an observer may subscribe or unsubscribe.
  /// An error an observer throws is kept as a [ListenerFailed], and the
  /// announcement goes on.
  void _notifyTurn(List<TEvent> events) {
    _publishing++;
    try {
      for (final event in events) {
        for (final observer in List<IObserver<TEvent>>.of(_turnObservers)) {
          try {
            observer.onEvent(event);
          } catch (error, trace) {
            _failures.add(ListenerFailed(error, trace, event));
          }
        }
      }
    } finally {
      _publishing--;
    }
  }

  /// Announces the match's [events] in order to every match observer, as
  /// [_notifyTurn] does for a move's.
  void _notifyMatch(List<IMatchEvent> events) {
    _publishing++;
    try {
      for (final event in events) {
        for (final observer in List<IObserver<IMatchEvent>>.of(
          _matchObservers,
        )) {
          try {
            observer.onEvent(event);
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
  /// to every failure observer. An error an observer throws while hearing a
  /// failure is dropped, not announced again, so a failing observer cannot
  /// start an endless chain.
  void _announceFailures() {
    if (_failures.isEmpty) return;
    final failures = List<ListenerFailed>.of(_failures);
    _failures.clear();
    _publishing++;
    try {
      for (final failure in failures) {
        for (final observer in List<IObserver<ListenerFailed>>.of(
          _failureObservers,
        )) {
          try {
            observer.onEvent(failure);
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
