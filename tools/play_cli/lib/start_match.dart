// TEMPORARY(cli): see docs/TEMPORARY.md
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/contracts/i_random_source.dart';
import 'package:domain/engine/events/i_listener_error_sink.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/move_counter.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/shared/i_game_variant_factory.dart';

/// Assembles a match of any variant from [factory]; the match is in the
/// menu. This is the one recipe every screen shares, and a stand-in for the
/// application layer's generic `StartGameUseCase`.
///
/// [random] is the match's only generator: the start state deals its opening
/// with it and keeps it. The scoring policy and the rules read the same move
/// count and playing time the engine keeps. [clock] times the match and
/// [listenerErrors] takes every error a listener throws.
GameEngine<TCell, TMove, TState> startMatch<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>
>(
  IGameVariantFactory<TCell, TMove, TPiece, TState> factory, {
  required IRandomSource random,
  required IClock clock,
  required IListenerErrorSink listenerErrors,
}) {
  final counter = MoveCounter();
  final timer = MatchTimer(clock);
  final scoring = factory.createScoringPolicy(counter, timer);
  return GameEngine<TCell, TMove, TState>(
    factory.createRules(scoring, counter, timer),
    factory.createInitialState(random),
    moveCounter: counter,
    timer: timer,
    history: factory.createHistory(),
    listenerErrors: listenerErrors,
    initial: MenuState<TCell, TMove, TState>(),
  );
}
