import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/progress.dart';

import '../i_use_case.dart';
import '../ports/i_progress_repository.dart';

/// Reads the saved progress of a game, for the home and level screens.
final class GetProgressUseCase implements IUseCase<GameId, Progress> {
  /// Creates the use case over the [progress] repository.
  const GetProgressUseCase(this._progress);

  final IProgressRepository _progress;

  @override
  Future<Progress> execute(GameId input) => _progress.load(input);
}
