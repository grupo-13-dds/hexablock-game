import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/board/board.dart';
import 'package:domain/capabilities/i_move_counted.dart';
import 'package:domain/capabilities/i_timed.dart';
import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/contracts/i_random_source.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/i_match_event.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/engine/events/listener_failed.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/commands/i_history_record.dart';
import 'package:domain/engine/commands/move_command.dart';
import 'package:domain/engine/commands/command_history.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/game_session.dart';
import 'package:domain/engine/i_match_timer.dart';
import 'package:domain/engine/i_move_counter.dart';
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/move_counter.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/engine/states/i_match_state.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/engine/no_random.dart';
import 'package:domain/engine/i_outcome.dart';
import 'package:domain/engine/lost.dart';
import 'package:domain/engine/still_playing.dart';
import 'package:domain/engine/won.dart';
import 'package:domain/engine/turn_template.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/shared/i_scoring_policy.dart';
import 'package:test/test.dart';

import '../support/test_shapes.dart';

/// A neutral fake game for engine tests: a counter that wins at 10 and loses
/// at -5. It belongs to no variant, so the engine tests prove it depends on
/// none (TST-02).
final class FakeCell implements IClonable<FakeCell> {
  const FakeCell();

  @override
  FakeCell clone() => FakeCell();
}

/// The state of the fake game. It holds a [random] like every variant's
/// state; by default the one that never draws.
final class FakeState implements IGameState<FakeCell, FakeState> {
  FakeState({
    this.counter = 0,
    int score = 0,
    Board<FakeCell>? board,
    this.random = const NoRandom(),
  }) : _score = score,
       board =
           board ?? Board<FakeCell>(TestShapes.hexagon(1), const HexGeometry());

  int counter;

  final IRandomSource random;

  @override
  int get score => _score;
  int _score;

  @override
  void addPoints(int points) {
    if (points < 0) {
      throw ArgumentError.value(points, 'points', 'must not be negative');
    }
    _score += points;
  }

  @override
  final Board<FakeCell> board;

  @override
  FakeState clone() => FakeState(
    counter: counter,
    score: score,
    board: board.clone(),
    random: random.clone(),
  );
}

final class FakeEvent implements IDomainEvent {
  const FakeEvent(this.delta);
  final int delta;

  @override
  String get name => 'FakeEvent';
}

/// Records the order of the template steps through the shared [log]. It
/// scores with `scoring` when one is given, and otherwise with a policy that
/// logs `score` and earns the distance the counter moved. Apply draws one
/// number from the state's generator, so a test can see whether a turn's
/// draws are rewound or kept; validate never draws (it has no side effects).
final class FakeRules
    extends TurnTemplate<FakeCell, int, FakeState, IDomainEvent> {
  FakeRules([List<String>? log, IScoringPolicy<FakeState>? scoring])
    : this._(log ?? [], scoring);

  FakeRules._(this.log, IScoringPolicy<FakeState>? scoring)
    : super(scoring ?? _FakeDistanceScoring(log));

  final List<String> log;

  @override
  ActionResult validate(FakeState state, int move) {
    log.add('validate');
    return move == 0
        ? const ActionResult.rejected('zero is not a move')
        : const ActionResult.accepted();
  }

  @override
  void apply(FakeState state, int move, List<IDomainEvent> events) {
    log.add('apply');
    state.random.nextInt(1000);
    state.counter += move;
    state.board.place(HexCoord.origin, const FakeCell());
    events.add(FakeEvent(move));
  }

  @override
  void resolve(FakeState state, List<IDomainEvent> events) {
    log.add('resolve');
  }

  @override
  void replenish(FakeState state, List<IDomainEvent> events) {
    log.add('replenish');
  }

  @override
  IOutcome evaluate(FakeState state) {
    log.add('evaluate');
    if (state.counter >= 10) return const Won();
    if (state.counter <= -5) return const Lost();
    return const StillPlaying();
  }
}

/// The default scoring of [FakeRules]: the distance the counter moved.
final class _FakeDistanceScoring implements IScoringPolicy<FakeState> {
  _FakeDistanceScoring(this._log);

  final List<String> _log;

  @override
  int pointsFor(FakeState before, FakeState after) {
    _log.add('score');
    return (after.counter - before.counter).abs();
  }
}

/// A move count a test sets by hand.
final class FakeMoveCounter implements IMoveCounted {
  FakeMoveCounter([this.moves = 0]);

  @override
  int moves;
}

/// A playing time a test sets by hand.
final class FakeTimed implements ITimed {
  FakeTimed([this.elapsed = Duration.zero]);

  @override
  Duration elapsed;
}

final class FakeClock implements IClock {
  Duration time = Duration.zero;

  @override
  Duration now() => time;
}

/// A session without undo for the fake game, on a new engine: [rules] are
/// plain [FakeRules] by default, [state] is the start state, [matchState]
/// the match state it starts in (the menu by default), [clock] times the
/// match, and [failures] listens for the [ListenerFailed] events it
/// announces (by default one that fails the test when it hears any).
/// [moveCounter] and [timer] replace the session's own counter and timer
/// when a test injects fakes.
GameSession<FakeCell, int, FakeState, IDomainEvent> fakeSession({
  IGameRules<FakeCell, int, FakeState, IDomainEvent>? rules,
  FakeState? state,
  IMatchState<FakeCell, int, FakeState> matchState = const MenuState(),
  IClock? clock,
  FakeListenerFailures? failures,
  IMoveCounter? moveCounter,
  IMatchTimer? timer,
}) => GameSession<FakeCell, int, FakeState, IDomainEvent>(
  GameEngine<FakeCell, int, FakeState, IDomainEvent>(
    rules ?? FakeRules(),
    state ?? FakeState(),
  ),
  matchState,
  moveCounter: moveCounter ?? MoveCounter(),
  timer: timer ?? MatchTimer(clock ?? FakeClock()),
)..subscribeFailures(failures ?? FakeListenerFailures.expectingNone());

/// A session with undo for the fake game, built like [fakeSession];
/// [history] keeps its moves (a [CommandHistory] with no limit by default).
UndoableGameSession<FakeCell, int, FakeState, IDomainEvent>
fakeUndoableSession({
  IGameRules<FakeCell, int, FakeState, IDomainEvent>? rules,
  FakeState? state,
  IMatchState<FakeCell, int, FakeState> matchState = const MenuState(),
  IClock? clock,
  FakeListenerFailures? failures,
  IMoveCounter? moveCounter,
  IMatchTimer? timer,
  IHistoryRecord<MoveCommand<FakeCell, int, FakeState, IDomainEvent>>? history,
}) => UndoableGameSession<FakeCell, int, FakeState, IDomainEvent>(
  GameEngine<FakeCell, int, FakeState, IDomainEvent>(
    rules ?? FakeRules(),
    state ?? FakeState(),
  ),
  matchState,
  moveCounter: moveCounter ?? MoveCounter(),
  timer: timer ?? MatchTimer(clock ?? FakeClock()),
  history: history ?? CommandHistory(),
)..subscribeFailures(failures ?? FakeListenerFailures.expectingNone());

/// Collects every event of a move ([TEvent], on the turn channel) and of
/// the match (on the match channel, through [match]) in the order the
/// session announced them; [onEachEvent] runs after each one. A test
/// subscribes it to both channels.
final class FakeRecordingListener<TEvent extends IDomainEvent>
    implements IObserver<TEvent> {
  final List<IDomainEvent> events = [];
  void Function(IDomainEvent event)? onEachEvent;

  /// This listener's observer of the match channel.
  late final IObserver<IMatchEvent> match = _FakeMatchChannel(this);

  List<String> get names => [for (final e in events) e.name];

  @override
  void onEvent(TEvent event) => _hear(event);

  void _hear(IDomainEvent event) {
    events.add(event);
    onEachEvent?.call(event);
  }
}

/// Hands each match event to the [FakeRecordingListener] it belongs to.
final class _FakeMatchChannel implements IObserver<IMatchEvent> {
  _FakeMatchChannel(this._listener);

  final FakeRecordingListener _listener;

  @override
  void onEvent(IMatchEvent event) => _listener._hear(event);
}

/// An observer of the failure channel that keeps every [ListenerFailed] the
/// session announces, in [failures].
final class FakeListenerFailures implements IObserver<ListenerFailed> {
  /// A listener the test reads itself.
  FakeListenerFailures();

  /// A listener for a test in which no observer may fail. The test fails at
  /// its end when it heard a failure, so an error thrown inside an observer
  /// (a failed `expect` included) is never lost.
  factory FakeListenerFailures.expectingNone() {
    final listener = FakeListenerFailures();
    addTearDown(() => expect(listener.failures, isEmpty));
    return listener;
  }

  final List<ListenerFailed> failures = [];

  @override
  void onEvent(ListenerFailed event) => failures.add(event);
}
