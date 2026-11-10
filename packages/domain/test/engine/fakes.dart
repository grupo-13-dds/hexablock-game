import 'package:domain/engine/commands/no_history.dart';
import 'package:domain/engine/commands/i_command.dart';
import 'package:domain/engine/commands/i_command_history.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/engine/i_match_context.dart';
import 'package:domain/engine/i_match_timer.dart';
import 'package:domain/engine/states/i_match_state.dart';
import 'package:domain/engine/states/match_action.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/engine/states/transition.dart';
import 'package:domain/engine/turn_result.dart';

import 'fake_game.dart';

/// A match context for testing one state on its own: a fake game state, the
/// fake rules, an optional [history], a recording [timer] and a counter set
/// by hand. It keeps no snapshots: [capture] and [restore] are not
/// supported, so a test that needs them (a move run by `ResolvingState`)
/// uses a real engine as the context.
final class FakeMatchContext
    implements IMatchContext<FakeCell, int, FakeState> {
  FakeMatchContext({
    FakeState? state,
    IGameRules<FakeCell, int, FakeState>? rules,
    this.history = const NoHistory(),
  }) : state = state ?? FakeState(),
       rules = rules ?? FakeRules();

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

  @override
  void commit(TurnResult<FakeState> result) {
    state = result.state;
    moveCounter.moves++;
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

/// A state the engine does not know, standing for [phase]. It records each
/// action it receives and, when given a [next] state, hands the action over
/// to it; otherwise it accepts the action and stays. It allows nothing.
final class FakeHandOverState implements IMatchState<FakeCell, int, FakeState> {
  FakeHandOverState(this.phase, {this.next});

  @override
  final MatchPhase phase;

  final IMatchState<FakeCell, int, FakeState>? next;
  final List<MatchAction<int>> requests = [];

  @override
  Transition<FakeCell, int, FakeState> handle(
    IMatchContext<FakeCell, int, FakeState> ctx,
    MatchAction<int> action,
  ) {
    requests.add(action);
    final target = next;
    return target == null ? const Transition() : Transition.handOver(target);
  }

  @override
  bool allows(
    IMatchContext<FakeCell, int, FakeState> ctx,
    MatchAction<int> action,
  ) => false;
}
