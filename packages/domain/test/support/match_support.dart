import 'package:domain/capabilities/i_move_counted.dart';
import 'package:domain/capabilities/i_timed.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/contracts/i_random_source.dart';
import 'package:domain/engine/commands/i_command_history.dart';
import 'package:domain/engine/commands/no_history.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/move_counter.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/shared/i_game_variant_factory.dart';

import '../engine/fake_game.dart';

/// An engine in the menu that starts from [state]. [rules] makes the rules
/// from the match's move count and playing time, which a scoring policy
/// reads. [history] is the history ([NoHistory] by default) and [clock]
/// times the match (a [FakeClock] by default). No listener may fail.
GameEngine<TCell, TMove, TState> engineFor<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TState extends IGameState<TCell, TState>
>(
  IGameRules<TCell, TMove, TState> Function(IMoveCounted moves, ITimed time)
  rules,
  TState state, {
  ICommandHistory history = const NoHistory(),
  IClock? clock,
}) {
  final counter = MoveCounter();
  final timer = MatchTimer(clock ?? FakeClock());
  return GameEngine<TCell, TMove, TState>(
    rules(counter, timer),
    state,
    moveCounter: counter,
    timer: timer,
    history: history,
    listenerErrors: FakeListenerErrorSink.expectingNone(),
    initial: MenuState<TCell, TMove, TState>(),
  );
}

/// The rules [factory] makes for a match whose move count is [moves] and
/// whose playing time is [time]: its scoring policy and its rules read them.
IGameRules<TCell, TMove, TState> factoryRules<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>
>(
  IGameVariantFactory<TCell, TMove, TPiece, TState> factory,
  IMoveCounted moves,
  ITimed time,
) => factory.createRules(factory.createScoringPolicy(moves, time), moves, time);

/// A match of any variant assembled only from [factory]'s products, the way
/// the start-game use case does it: the start state deals its opening with
/// [random] and keeps it. The match is in the menu.
GameEngine<TCell, TMove, TState> startMatch<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>
>(
  IGameVariantFactory<TCell, TMove, TPiece, TState> factory, {
  required IRandomSource random,
  IClock? clock,
}) => engineFor<TCell, TMove, TState>(
  (moves, time) => factoryRules(factory, moves, time),
  factory.createInitialState(random),
  history: factory.createHistory(),
  clock: clock,
);
