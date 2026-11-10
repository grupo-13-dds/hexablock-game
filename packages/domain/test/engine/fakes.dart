import 'package:domain/engine/commands/no_history.dart';
import 'package:domain/engine/commands/i_command.dart';
import 'package:domain/engine/commands/i_command_history.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/match_state_changed.dart';
import 'package:domain/engine/events/move_rejected.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/engine/i_match_context.dart';
import 'package:domain/engine/i_match_timer.dart';
import 'package:domain/engine/states/i_match_state.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/engine/states/action_result.dart';
import 'package:domain/engine/turn_result.dart';

import 'fake_game.dart';

/// A match context for testing one state on its own: a fake game state, the
/// fake rules, an optional [history], a recording [timer] and a counter set
/// by hand. It records the [current] state each [transitionTo] sets and
/// every event announced, in [events]; it drives no clock. It keeps no
/// snapshots: [capture] and [restore] are not supported, so a test that
/// needs them (a move run by `ResolvingState`) uses a real engine as the
/// context.
final class FakeMatchContext
    implements IMatchContext<FakeCell, int, FakeState> {
  FakeMatchContext({
    FakeState? state,
    IGameRules<FakeCell, int, FakeState>? rules,
    this.history = const NoHistory(),
  }) : state = state ?? FakeState(),
       rules = rules ?? FakeRules(),
       current = const MenuState();

  @override
  FakeState state;

  @override
  final IGameRules<FakeCell, int, FakeState> rules;

  @override
  final ICommandHistory history;

  @override
  final FakeMatchTimer timer = FakeMatchTimer();

  @override
  final FakeMoveCounter moveCounter = FakeMoveCounter();

  @override
  StateMemento<FakeState> capture() =>
      throw UnsupportedError('FakeMatchContext keeps no snapshots.');

  @override
  void restore(StateMemento<FakeState> memento) =>
      throw UnsupportedError('FakeMatchContext keeps no snapshots.');

  /// The state the last [transitionTo] made current, or the one the test
  /// started from.
  IMatchState<FakeCell, int, FakeState> current;

  /// Every event announced, in order.
  final List<IDomainEvent> events = [];

  @override
  void commit(TurnResult<FakeState> result) {
    state = result.state;
    moveCounter.moves++;
  }

  @override
  ActionResult transitionTo(
    IMatchState<FakeCell, int, FakeState> next, {
    List<IDomainEvent> events = const [],
  }) {
    current = next;
    this.events.addAll([MatchStateChanged(next.phase), ...events]);
    return const ActionResult.accepted();
  }

  @override
  ActionResult reject(String reason) {
    events.add(MoveRejected(reason));
    return ActionResult.rejected(reason);
  }
}

/// A match clock that records the calls the states make on it, in order.
final class FakeMatchTimer implements IMatchTimer {
  final List<String> calls = [];

  @override
  Duration get elapsed => Duration.zero;

  @override
  void start() => calls.add('start');

  @override
  void pause() => calls.add('pause');

  @override
  void resume() => calls.add('resume');
}

/// A history whose answers a test sets by hand; it records every call.
/// [undo] and [redo] change nothing and answer [canUndo] and [canRedo].
final class FakeCommandHistory implements ICommandHistory {
  FakeCommandHistory({this.canUndo = false, this.canRedo = false});

  final List<String> calls = [];

  @override
  bool canUndo;

  @override
  bool canRedo;

  @override
  bool run(ICommand command) {
    calls.add('run');
    return command.execute();
  }

  @override
  bool undo() {
    calls.add('undo');
    return canUndo;
  }

  @override
  bool redo() {
    calls.add('redo');
    return canRedo;
  }
}
