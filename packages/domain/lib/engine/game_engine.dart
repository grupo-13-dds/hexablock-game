import '../contracts/i_clonable.dart';
import '../capabilities/i_undoable.dart';
import 'commands/command_history.dart';
import 'commands/move_command.dart';
import 'events/i_domain_event.dart';
import 'events/i_domain_event_listener.dart';
import 'events/i_domain_event_publisher.dart';
import 'events/match_lost.dart';
import 'events/match_won.dart';
import 'events/state_restored.dart';
import 'i_game_rules.dart';
import 'i_game_state.dart';
import 'match_timer.dart';
import 'outcome.dart';
import 'states/i_match_control.dart';
import 'states/i_match_state.dart';
import 'states/menu_state.dart';
import 'turn_result.dart';

/// Runs one match of any variant: it plays moves through the rules, keeps the
/// current state and tells the listeners what happens.
///
/// Observer pattern: the subject ([IDomainEventPublisher]). State pattern: the
/// context, which delegates every action to the current [IMatchState]. Command
/// pattern: the client, which wraps each move in a [MoveCommand]. It depends
/// only on [IGameRules], so it knows no variant.
final class GameEngine<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IDomainEventPublisher {
  /// Creates the engine for a match that starts from [initialState] (copied).
  ///
  /// With a [history] the match supports undo and redo; with a [timer] the
  /// match clock starts, pauses and resumes with the match.
  GameEngine(
    this._rules,
    TState initialState, {
    CommandHistory? history,
    MatchTimer? timer,
  }) : _state = initialState.clone(),
       _history = history,
       _timer = timer {
    _control = _EngineControl<TCell, TMove, TState>(this);
    _matchState = MenuState<TMove>(_control);
  }

  final IGameRules<TCell, TMove, TState> _rules;
  final CommandHistory? _history;
  final MatchTimer? _timer;
  final List<IDomainEventListener> _listeners = [];
  TState _state;
  late final _EngineControl<TCell, TMove, TState> _control;
  late IMatchState<TMove> _matchState;
  bool _lastActionWorked = false;

  /// The current state of the game, as a copy: changing it changes nothing.
  TState get state => _state.clone();

  /// The current phase of the match.
  IMatchState<TMove> get matchState => _matchState;

  /// The undo and redo capability, or null when the game has no history.
  IUndoable? get undoable => _history;

  /// Starts the match.
  void start() => _act(() => _matchState.start());

  /// Plays [move]; returns whether the rules accepted it.
  bool play(TMove move) => _act(() => _matchState.play(move));

  /// Pauses the match.
  void pause() => _act(() => _matchState.pause());

  /// Continues a paused match.
  void resume() => _act(() => _matchState.resume());

  /// Takes the last move back; returns whether anything was undone.
  bool undo() => _act(() => _matchState.undo());

  /// Plays the last undone move again; returns whether anything was redone.
  bool redo() => _act(() => _matchState.redo());

  @override
  void subscribe(IDomainEventListener listener) {
    if (!_listeners.contains(listener)) _listeners.add(listener);
  }

  @override
  void unsubscribe(IDomainEventListener listener) {
    _listeners.remove(listener);
  }

  bool _act(IMatchState<TMove> Function() action) {
    _lastActionWorked = false;
    _matchState = action();
    return _lastActionWorked;
  }

  void _publish(IDomainEvent event) {
    for (final listener in List<IDomainEventListener>.of(_listeners)) {
      listener.onEvent(event);
    }
  }

  void _announceOutcome(Outcome outcome) {
    switch (outcome) {
      case Outcome.playing:
        break;
      case Outcome.won:
        _publish(MatchWon(_state.score));
      case Outcome.lost:
        _publish(MatchLost(_state.score));
    }
  }
}

/// What the match states may ask of the engine; private so the only public way
/// to act is through the current state (D-10).
final class _EngineControl<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IMatchControl<TMove> {
  _EngineControl(this._engine);

  final GameEngine<TCell, TMove, TState> _engine;

  @override
  Outcome playMove(TMove move) {
    final result = _run(move);
    _engine._announceOutcome(result.outcome);
    _engine._lastActionWorked = result.accepted;
    return result.outcome;
  }

  @override
  bool undoMove() {
    final worked = _engine._history?.undo() ?? false;
    if (worked) {
      _engine._publish(const StateRestored(wasUndo: true));
      _engine._lastActionWorked = true;
    }
    return worked;
  }

  @override
  Outcome? redoMove() {
    final history = _engine._history;
    if (history == null || !history.redo()) return null;
    _engine._publish(const StateRestored(wasUndo: false));
    final outcome = _engine._rules.evaluate(_engine._state);
    _engine._announceOutcome(outcome);
    _engine._lastActionWorked = true;
    return outcome;
  }

  @override
  void startClock() => _engine._timer?.start();

  @override
  void pauseClock() => _engine._timer?.pause();

  @override
  void resumeClock() => _engine._timer?.resume();

  @override
  void announce(IDomainEvent event) => _engine._publish(event);

  @override
  void transition(IMatchState<TMove> next) => _engine._matchState = next;

  TurnResult<TState> _run(TMove move) {
    TurnResult<TState>? last;
    final command = MoveCommand<TCell, TMove, TState>(
      rules: _engine._rules,
      move: move,
      readState: () => _engine._state,
      writeState: (state) => _engine._state = state,
      onResult: (result) {
        last = result;
        result.events.forEach(_engine._publish);
      },
    );
    final history = _engine._history;
    if (history != null) {
      history.run(command);
    } else {
      command.execute();
    }
    return last!;
  }
}
