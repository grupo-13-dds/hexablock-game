import 'package:application/i_use_case.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/progress.dart';

import 'i_high_score_view.dart';

/// Reads the best score kept for an endless game and shows it.
///
/// The presenter of the "Best" label of Lines and Merge (APP-04): it reads
/// the game's progress through the load use case `main` gives it, never the
/// repository, and shows the best of the whole game, the stage without a
/// level (`LevelId.none`). The screen asks for it when it opens and each
/// time the match's phase changes, so a new best shows once its match ends
/// and its result is kept.
final class HighScorePresenter {
  /// Creates the presenter that reads [_gameId]'s progress with [_load] and
  /// shows its best score on [_view].
  HighScorePresenter(this._load, this._gameId, this._view);

  final IUseCase<GameId, Progress> _load;
  final GameId _gameId;
  final IHighScoreView _view;

  /// Reads the best score and shows it.
  Future<void> refresh() async =>
      _view.showBest((await _load.execute(_gameId)).scoreFor(LevelId.none));
}
