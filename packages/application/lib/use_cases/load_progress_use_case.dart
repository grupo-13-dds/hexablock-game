import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/progress.dart';

import '../i_use_case.dart';
import '../ports/i_progress_repository.dart';

/// Gives back a game's saved progress, the best play of each stage: the
/// high score of Lines and Merge, the best stars and time of each Fit level,
/// for the screens that show them (APP-09).
///
/// One class for every game: its input is the `GameId` of the game to read.
/// A game never saved gives an empty progress, never a missing one.
final class LoadProgressUseCase implements IUseCase<GameId, Progress> {
  /// Creates the use case, reading through [repository].
  LoadProgressUseCase(this._repository);

  final IProgressRepository _repository;

  @override
  Future<Progress> execute(GameId input) => _repository.load(input);
}
