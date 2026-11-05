import '../contracts/i_clonable.dart';
import '../capabilities/i_undoable.dart';
import 'commands/command_history.dart';
import 'commands/move_command.dart';
import 'events/i_domain_event.dart';
import 'events/i_domain_event_listener.dart';
import 'events/i_domain_event_publisher.dart';
import 'events/match_lost.dart';
import 'events/match_paused.dart';
import 'events/match_resumed.dart';
import 'events/match_started.dart';
import 'events/match_won.dart';
import 'events/move_rejected.dart';
import 'events/state_restored.dart';
import 'i_game_rules.dart';
import 'i_game_state.dart';
import 'match_timer.dart';
import 'outcome.dart';
import 'states/i_match_state.dart';
import 'turn_result.dart';

/// Runs one match of any variant: it plays moves through the rules, keeps the
/// current state and tells the listeners what happens.
///
/// Observer pattern: the subject ([IDomainEventPublisher]). State pattern: the
/// context, which asks the current [IMatchState] what comes next and does the
/// work itself (rules, history, clock, events). Command
/// pattern: the client, which wraps each move in a [MoveCommand]. It depends
/// only on [IGameRules], so it knows no variant; it is given its first match
/// state, so it names no concrete one.
///
/// While the engine publishes events, any action a listener requests (play,
/// undo, redo, start, pause, resume) is refused by returning false, without a
/// new [MoveRejected]: a listener that reacts to a rejection by acting again
/// cannot start an endless chain. A turn sets the match state from its outcome
/// before its events go out, so a listener that throws leaves the engine
/// consistent (the state and the history entry stay). Every listener still
/// hears every event of the action; then the first exception a listener threw
/// reaches the caller of the action.
///
/// Every refusal, whether the rules refused the move or the match state
/// refused the action, reaches listeners the same way: one [MoveRejected].
final class GameEngine<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IDomainEventPublisher {
  /// Creates the engine for a match that starts from [initialState] (copied)
  /// in the match state [initial].
  ///
  /// With a [history] the match supports undo and redo; with a [timer] the
  /// match clock starts, pauses and resumes with the match.
  GameEngine(
    this._rules,
    TState initialState, {
    required IMatchState<TMove> initial,
    CommandHistory? history,
    MatchTimer? timer,
  }) : _state = initialState.clone(),
       _matchState = initial,
       _history = history,
       _timer = timer;

  final IGameRules<TCell, TMove, TState> _rules;
  final CommandHistory? _history;
  final MatchTimer? _timer;
  final List<IDomainEventListener> _listeners = [];
  TState _state;
  IMatchState<TMove> _matchState;
  TurnResult<TState>? _lastResult;
  int _publishing = 0;

  /// The current state of the game, as a copy: changing it changes nothing.
  TState get state => _state.clone();

  /// The current phase of the match.
  IMatchState<TMove> get matchState => _matchState;

  /// The undo and redo capability, or null when the game has no history.
  IUndoable? get undoable => _history;

  /// Starts the match.
  void start() {
    if (_publishing > 0) return;
    final next = _matchState.start();
    if (_refused(next)) return;
    _matchState = next;
    _timer?.start();
    _publish(const MatchStarted());
  }

  /// Plays [move]; returns whether the rules accepted it.
  bool play(TMove move) {
    if (_publishing > 0) return false;
    final resolving = _matchState.beginTurn();
    if (resolving == null) return _reject(_matchState.refusalReason);
    final previous = _matchState;
    _matchState = resolving;
    final TurnResult<TState> result;
    try {
      result = _runMove(move);
    } catch (_) {
      _matchState = previous;
      rethrow;
    }
    _land(resolving, result);
    return result.accepted;
  }

  /// Pauses the match.
  void pause() {
    if (_publishing > 0) return;
    final next = _matchState.pause();
    if (_refused(next)) return;
    _matchState = next;
    _timer?.pause();
    _publish(const MatchPaused());
  }

  /// Continues a paused match.
  void resume() {
    if (_publishing > 0) return;
    final next = _matchState.resume();
    if (_refused(next)) return;
    _matchState = next;
    _timer?.resume();
    _publish(const MatchResumed());
  }

  /// Takes the last move back; returns whether anything was undone.
  bool undo() {
    if (_publishing > 0) return false;
    if (!_matchState.allowsUndo) return _reject(_matchState.refusalReason);
    if (!(_history?.undo() ?? false)) {
      return _reject('there is nothing to undo');
    }
    _matchState = _matchState.afterUndo();
    _publish(const StateRestored(wasUndo: true));
    return true;
  }

  /// Plays the last undone move again; returns whether anything was redone.
  bool redo() {
    if (_publishing > 0) return false;
    final resolving = _matchState.beginTurn();
    if (resolving == null) return _reject(_matchState.refusalReason);
    final history = _history;
    if (history == null || !history.canRedo) {
      return _reject('there is nothing to redo');
    }
    final previous = _matchState;
    _matchState = resolving;
    _lastResult = null;
    final bool worked;
    try {
      worked = history.redo();
    } catch (_) {
      _matchState = previous;
      rethrow;
    }
    _land(resolving, _lastResult!, restored: worked);
    return worked;
  }

  @override
  void subscribe(IDomainEventListener listener) {
    if (!_listeners.contains(listener)) _listeners.add(listener);
  }

  @override
  void unsubscribe(IDomainEventListener listener) {
    _listeners.remove(listener);
  }

  /// Whether [next] means the current state refused the action; announces why.
  bool _refused(IMatchState<TMove> next) {
    if (!identical(next, _matchState)) return false;
    _reject(_matchState.refusalReason);
    return true;
  }

  /// Announces a rejection; always returns false.
  bool _reject(String reason) {
    _publish(MoveRejected(reason));
    return false;
  }

  /// Stores the state a finished turn lands on, then publishes its events,
  /// so a listener that throws leaves the engine consistent.
  void _land(
    IMatchState<TMove> resolving,
    TurnResult<TState> result, {
    bool restored = false,
  }) {
    _matchState = resolving.endTurn(result.outcome);
    final rejection = result.rejection;
    _deliver([
      if (rejection != null) MoveRejected(rejection),
      ...result.events,
      if (restored) const StateRestored(wasUndo: false),
      if (result.outcome == Outcome.won) MatchWon(_state.score),
      if (result.outcome == Outcome.lost) MatchLost(_state.score),
    ]);
  }

  TurnResult<TState> _runMove(TMove move) {
    final command = MoveCommand<TCell, TMove, TState>(
      rules: _rules,
      move: move,
      readState: () => _state,
      writeState: (state) => _state = state,
      onResult: (result) => _lastResult = result,
    );
    // Reset first, so a command that never reports a result fails fast here
    // instead of returning the previous turn's result.
    _lastResult = null;
    final history = _history;
    if (history != null) {
      history.run(command);
    } else {
      command.execute();
    }
    return _lastResult!;
  }

  void _publish(IDomainEvent event) => _deliver([event]);

  /// Sends every event to every listener, in order. A listener that throws
  /// does not stop the others or the later events; once all are delivered,
  /// the first exception is rethrown with its original stack trace.
  void _deliver(List<IDomainEvent> events) {
    Object? failure;
    StackTrace? failureTrace;
    _publishing++;
    try {
      for (final event in events) {
        for (final listener in List<IDomainEventListener>.of(_listeners)) {
          try {
            listener.onEvent(event);
          } catch (error, trace) {
            failure ??= error;
            failureTrace ??= trace;
          }
        }
      }
    } finally {
      _publishing--;
    }
    if (failure != null) Error.throwWithStackTrace(failure, failureTrace!);
  }
}
