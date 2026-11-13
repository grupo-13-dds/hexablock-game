import '../engine/game_result.dart';
import 'i_progress_model.dart';
import 'progress.dart';

/// Keeps the best stars earned in each level.
///
/// Strategy pattern: a concrete strategy. It keeps the stars under the
/// result's level id, whatever that id is; only a variant with levels
/// creates this model. The high score is left alone.
final class LevelStarsProgress implements IProgressModel {
  /// Creates the model.
  const LevelStarsProgress();

  @override
  Progress record(Progress saved, GameResult result) {
    if (result.stars <= saved.starsFor(result.levelId)) return saved;
    return saved.withStars(result.levelId, result.stars);
  }
}
