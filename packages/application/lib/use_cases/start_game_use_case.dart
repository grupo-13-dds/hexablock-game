import 'package:domain/contracts/i_clock.dart';
import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/i_game_session.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/move_counter.dart';
import 'package:domain/engine/seeded_random.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/shared/i_game_variant_factory.dart';

import '../i_use_case.dart';
import 'start_game_request.dart';

/// Starts a match of one variant and gives back its session, already
/// playing.
///
/// One generic class for every variant (ARC-03): `main` creates one per
/// variant with that variant's factory, and nothing here names a game. It
/// only assembles the match from the factory's products, in this order: a
/// new move counter and a new timer for the match, the scoring policy and
/// the rules reading them, the board and the pieces, which the factory
/// combines into the start state with the match's generator, the engine on
/// that state, and the session the factory chooses, which it then starts.
///
/// The output is [TSession], the factory's own session class, so a game
/// with undo comes back as an `IUndoable` without a type check, and one
/// without undo (Lines) comes back without it (§3.2).
final class StartGameUseCase<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>,
  TSession extends IGameSession<TCell, TMove, TState>
>
    implements IUseCase<StartGameRequest, TSession> {
  /// Creates the use case for the variant [_factory] makes, timing every
  /// match with [_clock].
  StartGameUseCase(this._factory, this._clock);

  final IGameVariantFactory<TCell, TMove, TPiece, TState, TSession> _factory;
  final IClock _clock;

  @override
  Future<TSession> execute(StartGameRequest input) async {
    final counter = MoveCounter();
    final timer = MatchTimer(_clock);
    final scoring = _factory.createScoringPolicy(counter, timer);
    final rules = _factory.createRules(scoring, counter, timer);
    final state = _factory.createInitialState(
      _factory.createBoardBuilder().build(),
      _factory.createPieceSource(),
      SeededRandom(input.seed),
    );
    final session = _factory.createSession(
      GameEngine<TCell, TMove, TState>(rules, state),
      MenuState<TCell, TMove, TState>(),
      moveCounter: counter,
      timer: timer,
    );
    session.start();
    return session;
  }
}
