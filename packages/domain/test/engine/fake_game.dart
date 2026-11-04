import 'package:domain/board/hex_board.dart';
import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/i_domain_event_listener.dart';
import 'package:domain/engine/i_clock.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/engine/outcome.dart';
import 'package:domain/engine/turn_template.dart';
import 'package:domain/engine/validation.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/shape_outlines.dart';

/// A neutral fake game for engine tests: a counter that wins at 10 and loses
/// at -5. It belongs to no variant, so the engine tests prove it depends on
/// none (TST-02).
final class FakeCell implements IClonable<FakeCell> {
  const FakeCell();

  @override
  FakeCell clone() => this;
}

final class FakeState implements IGameState<FakeCell, FakeState> {
  FakeState({this.counter = 0, this.score = 0, HexBoard<FakeCell>? board})
    : board = board ?? HexBoard<FakeCell>(ShapeOutlines.hexagon(1));

  int counter;

  @override
  int score;

  @override
  final HexBoard<FakeCell> board;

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

/// Records the order of the template steps through the shared [log].
final class FakeRules extends TurnTemplate<FakeCell, int, FakeState> {
  FakeRules([List<String>? log]) : log = log ?? [];

  final List<String> log;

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
    state.counter += move;
    state.board.place(HexCoord.origin, const FakeCell());
    events.add(FakeEvent(move));
  }

  @override
  void resolve(FakeState state, List<IDomainEvent> events) {
    log.add('resolve');
  }

  @override
  int score(FakeState before, FakeState after, List<IDomainEvent> events) {
    log.add('score');
    return (after.counter - before.counter).abs();
  }

  @override
  Outcome evaluate(FakeState state) {
    log.add('evaluate');
    if (state.counter >= 10) return Outcome.won;
    if (state.counter <= -5) return Outcome.lost;
    return Outcome.playing;
  }
}

final class FakeClock implements IClock {
  Duration time = Duration.zero;

  @override
  Duration now() => time;
}

/// Collects every event in order; [onEachEvent] runs after each one.
final class RecordingListener implements IDomainEventListener {
  final List<IDomainEvent> events = [];
  void Function(IDomainEvent event)? onEachEvent;

  List<String> get names => [for (final e in events) e.name];

  @override
  void onEvent(IDomainEvent event) {
    events.add(event);
    onEachEvent?.call(event);
  }
}
