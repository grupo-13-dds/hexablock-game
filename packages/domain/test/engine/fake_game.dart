import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/board/board.dart';
import 'package:domain/capabilities/i_move_counted.dart';
import 'package:domain/capabilities/i_timed.dart';
import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/contracts/i_random_source.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/i_domain_event_listener.dart';
import 'package:domain/engine/events/i_listener_error_sink.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/engine/outcome.dart';
import 'package:domain/engine/turn_template.dart';
import 'package:domain/engine/validation.dart';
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

final class FakeState implements IGameState<FakeCell, FakeState> {
  FakeState({this.counter = 0, this.score = 0, Board<FakeCell>? board})
    : board =
          board ?? Board<FakeCell>(TestShapes.hexagon(1), const HexGeometry());

  int counter;

  @override
  int score;

  @override
  final Board<FakeCell> board;

  @override
  FakeState clone() =>
      FakeState(counter: counter, score: score, board: board.clone());
}

final class FakeEvent implements IDomainEvent {
  const FakeEvent(this.delta);
  final int delta;

  @override
  String get name => 'FakeEvent';
}

/// Records the order of the template steps through the shared [log]. It
/// scores with `scoring` when one is given, and otherwise with a policy that
/// logs `score` and earns the distance the counter moved. Given a [random],
/// apply draws one number from it, so a test can see whether a turn's draws
/// are rewound or kept; validate never draws (it has no side effects).
final class FakeRules extends TurnTemplate<FakeCell, int, FakeState> {
  FakeRules([
    List<String>? log,
    IScoringPolicy<FakeState>? scoring,
    IRandomSource? random,
  ]) : this._(log ?? [], scoring, random);

  FakeRules._(this.log, IScoringPolicy<FakeState>? scoring, this.random)
    : super(scoring ?? _FakeDistanceScoring(log));

  final List<String> log;
  final IRandomSource? random;

  @override
  Validation validate(FakeState state, int move) {
    log.add('validate');
    return move == 0
        ? const Validation.rejected('zero is not a move')
        : const Validation.accepted();
  }

  @override
  void apply(FakeState state, int move, List<IDomainEvent> events) {
    log.add('apply');
    random?.nextInt(1000);
    state.counter += move;
    state.board.place(HexCoord.origin, const FakeCell());
    events.add(FakeEvent(move));
  }

  @override
  void resolve(FakeState state, List<IDomainEvent> events) {
    log.add('resolve');
  }

  @override
  Outcome evaluate(FakeState state) {
    log.add('evaluate');
    if (state.counter >= 10) return Outcome.won;
    if (state.counter <= -5) return Outcome.lost;
    return Outcome.playing;
  }
}

/// The default scoring of [FakeRules]: the distance the counter moved.
final class _FakeDistanceScoring implements IScoringPolicy<FakeState> {
  _FakeDistanceScoring(this._log);

  final List<String> _log;

  @override
  int pointsFor(FakeState before, FakeState after, List<IDomainEvent> events) {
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

/// Collects every event in order; [onEachEvent] runs after each one.
final class FakeRecordingListener implements IDomainEventListener {
  final List<IDomainEvent> events = [];
  void Function(IDomainEvent event)? onEachEvent;

  List<String> get names => [for (final e in events) e.name];

  @override
  void onEvent(IDomainEvent event) {
    events.add(event);
    onEachEvent?.call(event);
  }
}

/// A sink that collects what the engine reports: each listener error in
/// [errors] and the event it was thrown on, at the same index, in [events].
final class FakeListenerErrorSink implements IListenerErrorSink {
  /// A sink the test reads itself.
  FakeListenerErrorSink();

  /// A sink for a test in which no listener may fail. The test fails at its
  /// end when anything was reported, so an error thrown inside a listener (a
  /// failed `expect` included) is never lost.
  factory FakeListenerErrorSink.expectingNone() {
    final sink = FakeListenerErrorSink();
    addTearDown(() => expect(sink.errors, isEmpty));
    return sink;
  }

  final List<Object> errors = [];
  final List<IDomainEvent> events = [];

  @override
  void report(Object error, StackTrace trace, IDomainEvent event) {
    errors.add(error);
    events.add(event);
  }
}
