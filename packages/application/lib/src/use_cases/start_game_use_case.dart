import 'package:domain/contracts/i_clock.dart';
import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/contracts/i_random_source.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/states/menu_state.dart';

import '../i_use_case.dart';
import '../ports/i_variant_factory_provider.dart';
import '../session/game_session.dart';
import '../session/start_game_request.dart';

/// Starts a match of one variant and returns its [GameSession].
///
/// One generic class for every variant (§3.4): `main` creates one typed
/// instance per variant with that variant's provider. It only orchestrates:
/// the variant's factory builds the rules, the initial state and the history,
/// and the engine runs the match.
final class StartGameUseCase<
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>
>
    implements IUseCase<StartGameRequest, GameSession<TCell, TMove, TState>> {
  /// Creates the use case with the variant's [providers], the [clock] that
  /// times every match and the random source that draws [seeds].
  StartGameUseCase({
    required IVariantFactoryProvider<TCell, TMove, TPiece, TState> providers,
    required IClock clock,
    required IRandomSource seeds,
  }) : _providers = providers,
       _clock = clock,
       _seeds = seeds;

  /// The largest seed drawn plus one: seeds fit in 31 bits on every platform.
  static const int _seedLimit = 0x7FFFFFFF;

  final IVariantFactoryProvider<TCell, TMove, TPiece, TState> _providers;
  final IClock _clock;
  final IRandomSource _seeds;

  @override
  Future<GameSession<TCell, TMove, TState>> execute(
    StartGameRequest input,
  ) async {
    // 1. Each match has its own timer. Today the factory needs it too (UC-4).
    final timer = MatchTimer(_clock);
    final factory = await _providers.forPlay(input.levelId, timer);
    // 2. The factory builds the parts of the match.
    final rules = factory.createRules();
    final seed = input.seed ?? _seeds.nextInt(_seedLimit);
    final engine = GameEngine<TCell, TMove, TState>(
      rules,
      factory.createInitialState(seed),
      initial: MenuState<TCell, TMove, TState>(),
      history: factory.createHistory(),
      timer: timer,
    );
    // 3. The match starts and the session is handed out.
    engine.start();
    return openSession(
      SessionParts<TCell, TMove, TState>(
        gameId: factory.gameId,
        levelId: input.levelId,
        engine: engine,
        rules: rules,
        timer: timer,
        progressModel: factory.createProgressModel(),
      ),
    );
  }
}
