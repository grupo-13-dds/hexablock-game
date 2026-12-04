import 'package:domain/engine/commands/i_history_record.dart';
import 'package:domain/engine/commands/move_command.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/events/i_match_event.dart';
import 'package:domain/engine/events/move_rejected.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/engine/i_match_context.dart';
import 'package:domain/engine/states/i_match_state.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/turn_result.dart';

import 'fake_game.dart';

/// A match context for testing one state on its own: a fake game state and
/// the fake rules. It records the [current] state each [transitionTo] sets
/// and every event announced, in [events]; it drives no clock and keeps no
/// snapshots: [playTurn] asks the rules for the turn and keeps its state
/// when it was accepted.
final class FakeMatchContext
    implements IMatchContext<FakeCell, int, FakeState> {
  FakeMatchContext({
    FakeState? state,
    IGameRules<FakeCell, int, FakeState, IDomainEvent>? rules,
  }) : state = state ?? FakeState(),
       rules = rules ?? FakeRules(),
       current = const MenuState();

  @override
  FakeState state;

  @override
  final IGameRules<FakeCell, int, FakeState, IDomainEvent> rules;

  @override
  Duration get elapsed => Duration.zero;

  /// The state the last [transitionTo] made current, or the one the test
  /// started from.
  IMatchState<FakeCell, int, FakeState> current;

  /// Every event announced, in order.
  final List<IDomainEvent> events = [];

  /// The phase of each state [transitionTo] made current, in order.
  final List<MatchPhase> entered = [];

  @override
  TurnResult<FakeState, IDomainEvent> playTurn(int move) {
    final result = rules.takeTurn(state, move);
    if (result.accepted) state = result.state;
    return result;
  }

  @override
  ActionResult transitionTo(
    IMatchState<FakeCell, int, FakeState> next, {
    List<IMatchEvent> events = const [],
  }) {
    current = next;
    this.events.addAll(events);
    entered.add(next.phase);
    return const ActionResult.accepted();
  }

  @override
  ActionResult reject(String reason) {
    events.add(MoveRejected(reason));
    return ActionResult.rejected(reason);
  }
}

/// A history whose answers a test sets by hand; it records every call.
/// [undo] and [redo] change nothing and answer [canUndo] and [canRedo]; it
/// keeps no command, so [done] and [undone] are empty. The states see it as
/// the narrow `ICommandHistory`, a session as the wide view.
final class FakeCommandHistory
    implements
        IHistoryRecord<MoveCommand<FakeCell, int, FakeState, IDomainEvent>> {
  FakeCommandHistory({this.canUndo = false, this.canRedo = false});

  final List<String> calls = [];

  @override
  bool canUndo;

  @override
  bool canRedo;

  @override
  void record(MoveCommand<FakeCell, int, FakeState, IDomainEvent> command) =>
      calls.add('record');

  @override
  List<MoveCommand<FakeCell, int, FakeState, IDomainEvent>> get done =>
      const [];

  @override
  List<MoveCommand<FakeCell, int, FakeState, IDomainEvent>> get undone =>
      const [];

  @override
  void refill({
    required List<MoveCommand<FakeCell, int, FakeState, IDomainEvent>> done,
    required List<MoveCommand<FakeCell, int, FakeState, IDomainEvent>> undone,
  }) => calls.add('refill');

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
