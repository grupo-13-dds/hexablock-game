import '../contracts/i_clonable.dart';
import '../capabilities/i_undoable.dart';
import 'commands/command_history.dart';
import 'commands/move_command.dart';
import 'events/i_domain_event.dart';
import 'events/i_domain_event_listener.dart';
import 'events/i_domain_event_publisher.dart';
import 'events/match_state_changed.dart';
import 'i_game_rules.dart';
import 'i_game_state.dart';
import 'match_timer.dart';
import 'states/i_match_state.dart';

/// Runs one match of any variant.
///
/// State pattern: the context. Every request (start, play, pause, resume,
/// undo, redo) goes to the current [IMatchState] together with the parts it
/// needs: the engine itself, the timer, the move wrapped in a [MoveCommand]
/// around the rules, or the history. The state does the work and sets the
/// next phase through [changeState]; the engine never decides which phase
/// comes next and names none. Command pattern: the client, which wraps each
/// move in a [MoveCommand]. Observer pattern: the subject
/// ([IDomainEventPublisher]); [changeState] is the only place that announces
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
    implements IDomainEventPublisher, IUndoable {
  /// Creates the engine for a match that starts from [initialState] (copied)
  /// in the match state [initial].
  ///
  /// With a [history] the match supports undo and redo; with a [timer] the
  /// match clock starts, pauses and resumes with the match.
  GameEngine(
    this._rules,
    TState initialState, {
    required IMatchState<TCell, TMove, TState> initial,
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
  IMatchState<TCell, TMove, TState> _matchState;
  int _publishing = 0;
  int _requests = 0;
  (Object, StackTrace)? _failure;

  /// The current state of the game, as a copy: changing it changes nothing.
  TState get state => _state.clone();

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
  void start() => _request(() => _matchState.start(this, _timer));

  /// Plays [move]; returns whether it was played.
  bool play(TMove move) => _request(
    () => _matchState.play(
      this,
      MoveCommand<TCell, TMove, TState>(
        rules: _rules,
        move: move,
        readState: () => _state,
        writeState: (state) => _state = state,
      ),
      _history,
    ),
  );

  /// Pauses the match.
  void pause() => _request(() => _matchState.pause(this, _timer));

  /// Resumes a paused match.
  void resume() => _request(() => _matchState.resume(this, _timer));

  /// Takes the last move back; returns whether anything was undone.
  @override
  bool undo() => _request(() => _matchState.undo(this, _history));

  /// Plays the last taken-back move again; returns whether it was played.
  @override
  bool redo() => _request(() => _matchState.redo(this, _history));

  /// Sets the match state to [next], announcing the change.
  ///
  /// Called by the match states. [before] is announced first, still in the
  /// current phase (a turn's events, or why a request was refused). Then, if
  /// [next] is a different phase, the engine switches to it and announces a
  /// [MatchStateChanged] followed by [after] (`MatchWon`, `MatchPaused`…).
  /// Setting the phase the match is already in announces no change, only
  /// [before] and [after]. Like every request, a call made by a listener
  /// while events are being announced is ignored.
  void changeState(
    IMatchState<TCell, TMove, TState> next, {
    List<IDomainEvent> before = const [],
    List<IDomainEvent> after = const [],
  }) {
    if (_publishing > 0) return;
    _deliver(before);
    if (identical(next, _matchState)) {
      _deliver(after);
    } else {
      _matchState = next;
      _deliver([MatchStateChanged(next.name), ...after]);
    }
    if (_requests == 0) _throwFailure();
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
    _requests++;
    try {
      final done = request();
      _throwFailure();
      return done;
    } finally {
      _requests--;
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
