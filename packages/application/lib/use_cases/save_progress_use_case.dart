import 'package:domain/engine/game_result.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/i_progress_model.dart';
import 'package:domain/shared/progress.dart';

import '../i_use_case.dart';
import '../ports/i_progress_repository.dart';

/// Records a finished play in its game's saved progress and gives back the
/// progress after it (APP-09).
///
/// One class for every variant: it reads the saved progress, records the
/// result as the best of its stage when the game's progress model ranks it
/// above the stage's best (a higher score for Lines and Merge; more stars,
/// then less time, for Fit), and saves the outcome. `main` builds one per
/// game from that game's factory, giving it the factory's `gameId` and
/// `createProgressModel()`, so the use case never asks which game it saves. Its input is the `GameResult` the session
/// announces with `MatchWon` or `MatchLost`.
final class SaveProgressUseCase implements IUseCase<GameResult, Progress> {
  /// Creates the use case, saving through [repository] under [gameId] and
  /// deciding with [model].
  SaveProgressUseCase(this._repository, this._gameId, this._model);

  final IProgressRepository _repository;
  final GameId _gameId;
  final IProgressModel _model;

  @override
  Future<Progress> execute(GameResult input) async {
    final saved = await _repository.load(_gameId);
    final progress = saved.record(input, _model);
    await _repository.save(_gameId, progress);
    return progress;
  }
}
