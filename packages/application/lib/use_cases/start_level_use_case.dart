import 'package:domain/contracts/i_clock.dart';
import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/i_game_session.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/i_level_factory_source.dart';

import '../i_use_case.dart';
import '../ports/i_level_catalog.dart';
import 'start_game_request.dart';
import 'start_game_use_case.dart';

/// Starts the level the player picked, by its id, and gives back its
/// started match.
///
/// One class for every level-based game (Fit, and Sort later). It loads the
/// level from the catalog, asks the game's `ILevelFactorySource` for that
/// level's factory, and runs `StartGameUseCase` with it, so the assembly of
/// a match is written once. A level is hand-designed and has no randomness,
/// so the match gets a fixed seed, which the level's factory ignores (Fit
/// gives its match a `NoRandom`). `main` gives it the game's catalog and
/// source; a screen gives it only a `LevelId`.
///
/// Throws [ArgumentError] when the id is not in the catalog.
final class StartLevelUseCase<
  TLevel extends Object,
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>,
  TSession extends IGameSession<TCell, TMove, TState>
>
    implements IUseCase<LevelId, TSession> {
  /// Creates the use case over [catalog], making each level's factory with
  /// [source] and timing its match with [clock].
  StartLevelUseCase(this._catalog, this._source, this._clock);

  /// The seed every level's match gets; no level draws from it.
  static const _levelSeed = 0;

  final ILevelCatalog<TLevel> _catalog;
  final ILevelFactorySource<TLevel, TCell, TMove, TPiece, TState, TSession>
  _source;
  final IClock _clock;

  @override
  Future<TSession> execute(LevelId input) async {
    final level = await _catalog.level(input);
    final factory = _source.forLevel(level);
    return StartGameUseCase(
      factory,
      _clock,
    ).execute(const StartGameRequest(seed: _levelSeed));
  }
}
