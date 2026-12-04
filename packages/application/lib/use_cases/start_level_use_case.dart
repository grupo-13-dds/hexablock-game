import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/i_game_session.dart';
import 'package:domain/engine/i_game_state.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/i_game_variant_factory.dart';
import 'package:domain/shared/i_level_factory_source.dart';

import '../i_use_case.dart';
import '../ports/i_level_catalog.dart';
import 'start_game_request.dart';

/// Starts the level the player picked, by its id, and gives back whether
/// its match accepted the start.
///
/// One class for every level-based game (Fit, and Sort later). It loads the
/// level from the catalog, asks the game's `ILevelFactorySource` for that
/// level's factory, and runs the start its start function gives for that
/// factory, so the assembly of a match is written once, in
/// `StartGameUseCase`. It never builds a use case itself (COMPOSITION-ROOT):
/// `main` writes that function, which builds the `StartGameUseCase` over the
/// game's clock and active-match slot and wraps it with the logging aspect.
/// A level is hand-designed and has no randomness, so the match gets a
/// fixed seed, which the level's factory ignores (Fit gives its match a
/// `NoRandom`). `main` gives it the game's catalog and source; a screen
/// gives it only a `LevelId`.
///
/// Throws [ArgumentError] when the id is not in the catalog.
final class StartLevelUseCase<
  TLevel extends Object,
  TCell extends IClonable<TCell>,
  TMove extends Object,
  TPiece extends Object,
  TState extends IGameState<TCell, TState>,
  TEvent extends IDomainEvent,
  TSession extends IGameSession<TCell, TMove, TState, TEvent>
>
    implements IUseCase<LevelId, ActionResult> {
  /// Creates the use case over [_catalog], making each level's factory with
  /// [_source] and starting its match with the start [_startFor] gives.
  StartLevelUseCase(this._catalog, this._source, this._startFor);

  /// The seed every level's match gets; no level draws from it.
  static const _levelSeed = 0;

  final ILevelCatalog<TLevel> _catalog;
  final ILevelFactorySource<
    TLevel,
    TCell,
    TMove,
    TPiece,
    TState,
    TEvent,
    TSession
  >
  _source;
  final IUseCase<StartGameRequest, ActionResult> Function(
    IGameVariantFactory<TCell, TMove, TPiece, TState, TEvent, TSession> factory,
  )
  _startFor;

  @override
  Future<ActionResult> execute(LevelId input) async {
    final level = await _catalog.level(input);
    final factory = _source.forLevel(level);
    return _startFor(factory).execute(const StartGameRequest(seed: _levelSeed));
  }
}
