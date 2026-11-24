import 'package:domain/capabilities/i_move_counted.dart';
import 'package:domain/capabilities/i_timed.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/contracts/i_random_source.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/engine/i_game_session.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/move_counter.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/shared/i_game_variant_factory.dart';

import '../engine/fake_game.dart';

/// A match of [factory]'s variant, in the menu, the way the start-game use
/// case will assemble one: a new move counter and a new timer for this
/// match, the rules [rules] makes from them (a scoring policy reads them),
/// a new engine that starts from [state], and the session the factory
/// creates around that engine, starting in `MenuState`. [clock] times the
/// match (a [FakeClock] by default). No listener may fail.
TSession sessionFor<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>,
  TSession extends IGameSession<TCell, TMove, TState>
>(
  IGameVariantFactory<TCell, TMove, TPiece, TState, TSession> factory,
  IGameRules<TCell, TMove, TState> Function(IMoveCounted moves, ITimed time)
  rules,
  TState state, {
  IClock? clock,
}) {
  final counter = MoveCounter();
  final timer = MatchTimer(clock ?? FakeClock());
  return factory.createSession(
    GameEngine<TCell, TMove, TState>(rules(counter, timer), state),
    MenuState<TCell, TMove, TState>(),
    moveCounter: counter,
    timer: timer,
    listenerErrors: FakeListenerErrorSink.expectingNone(),
  );
}

/// The rules [factory] makes for a match whose move count is [moves] and
/// whose playing time is [time]: its scoring policy and its rules read them.
IGameRules<TCell, TMove, TState> factoryRules<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>,
  TSession extends IGameSession<TCell, TMove, TState>
>(
  IGameVariantFactory<TCell, TMove, TPiece, TState, TSession> factory,
  IMoveCounted moves,
  ITimed time,
) => factory.createRules(factory.createScoringPolicy(moves, time), moves, time);

/// The start state [factory] builds for a new match: the board from its
/// builder and the pieces from its source, combined by its
/// `createInitialState`, which deals the opening with [random]. This is how
/// the start code assembles the parts.
TState initialStateOf<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>,
  TSession extends IGameSession<TCell, TMove, TState>
>(
  IGameVariantFactory<TCell, TMove, TPiece, TState, TSession> factory,
  IRandomSource random,
) => factory.createInitialState(
  factory.createBoardBuilder().build(),
  factory.createPieceSource(),
  random,
);

/// A match of any variant assembled only from [factory]'s products (see
/// [sessionFor]): the start state deals its opening with [random] and keeps
/// it. The match is in the menu.
TSession startMatch<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>,
  TSession extends IGameSession<TCell, TMove, TState>
>(
  IGameVariantFactory<TCell, TMove, TPiece, TState, TSession> factory, {
  required IRandomSource random,
  IClock? clock,
}) => sessionFor(
  factory,
  (moves, time) => factoryRules(factory, moves, time),
  initialStateOf(factory, random),
  clock: clock,
);
