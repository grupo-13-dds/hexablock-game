import 'game_result.dart';
import 'i_progress_model.dart';
import 'progress.dart';

/// Keeps the best stars earned in each level.
///
/// Strategy pattern: a concrete strategy. A result with no level id changes
/// nothing; the high score is left alone.
final class LevelStarsProgress implements IProgressModel {
  /// Creates the model.
  const LevelStarsProgress();

  @override
  Progress record(Progress saved, GameResult result) {
    final levelId = result.levelId;
    if (levelId == null || result.stars <= saved.starsFor(levelId)) {
      return saved;
    }
    return saved.withStars(levelId, result.stars);
  }
}
