import 'package:domain/board/i_board_builder.dart';
import 'package:domain/capabilities/i_move_counted.dart';
import 'package:domain/capabilities/i_timed.dart';
import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/contracts/i_random_source.dart';
import 'package:domain/engine/commands/i_command.dart';
import 'package:domain/engine/commands/i_command_history.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/engine/i_match_context.dart';
import 'package:domain/engine/i_match_timer.dart';
import 'package:domain/engine/states/i_match_state.dart';
import 'package:domain/engine/states/match_action.dart';
import 'package:domain/engine/states/transition.dart';
import 'package:domain/engine/turn_result.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/i_game_variant_factory.dart';
import 'package:domain/shared/i_piece_source.dart';
import 'package:domain/shared/i_progress_model.dart';
import 'package:domain/shared/i_scoring_policy.dart';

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
    this.history,
  }) : state = state ?? FakeState(),
       rules = rules ?? FakeRules();

  @override
  FakeState state;

  @override
  final IGameRules<FakeCell, int, FakeState> rules;

  @override
  final ICommandHistory? history;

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

/// A phase the engine does not know. It records each action it receives
/// and, when given a [next] phase, hands the action over to it; otherwise it
/// accepts the action and stays. It allows nothing.
final class FakeHandOverState implements IMatchState<FakeCell, int, FakeState> {
  FakeHandOverState(this.name, {this.next});

  @override
  final String name;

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

/// A variant factory whose rules, start state and history a test chooses,
/// so a test can build a `GameEngine` around any rules, including the fake
/// game's, through the engine's only constructor.
///
/// [rules] receives what the engine hands to `createRules`: the scoring
/// policy, the move counter, the timer and the engine's generator, so rules
/// that draw use the engine's generator. [state] receives the generator too.
/// [history] makes the history (none when it is null). [scoring] makes the
/// scoring policy; without it the factory hands itself over as a policy
/// that must not be asked for points, for rules that score on their own.
/// The parts the engine never uses (board builder, piece source, progress
/// model, id) throw [UnsupportedError].
final class FakeVariantFactory<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>
    implements
        IGameVariantFactory<TCell, TMove, Object, TState>,
        IScoringPolicy<TState> {
  FakeVariantFactory({
    required this.rules,
    required this.state,
    this.history,
    this.scoring,
  });

  final IGameRules<TCell, TMove, TState> Function(
    IScoringPolicy<TState> scoring,
    IMoveCounted moves,
    ITimed time,
    IRandomSource random,
  )
  rules;
  final TState Function(IRandomSource random) state;
  final ICommandHistory? Function()? history;
  final IScoringPolicy<TState> Function(IMoveCounted moves, ITimed time)?
  scoring;

  @override
  IScoringPolicy<TState> createScoringPolicy(IMoveCounted moves, ITimed time) =>
      scoring?.call(moves, time) ?? this;

  @override
  IGameRules<TCell, TMove, TState> createRules(
    IScoringPolicy<TState> scoring,
    IMoveCounted moves,
    ITimed time,
    IRandomSource random,
  ) => rules(scoring, moves, time, random);

  @override
  TState createInitialState(IRandomSource random) => state(random);

  @override
  ICommandHistory? createHistory() => history?.call();

  /// The placeholder policy handed over when no [scoring] was given.
  @override
  int pointsFor(TState before, TState after, List<IDomainEvent> events) =>
      throw UnsupportedError('This FakeVariantFactory was given no scoring.');

  @override
  GameId get gameId => throw UnsupportedError('Not used by the engine.');

  @override
  IBoardBuilder<TCell> createBoardBuilder() =>
      throw UnsupportedError('Not used by the engine.');

  @override
  IPieceSource<Object> createPieceSource() =>
      throw UnsupportedError('Not used by the engine.');

  @override
  IProgressModel createProgressModel() =>
      throw UnsupportedError('Not used by the engine.');
}
