import '../engine/game_result.dart';
import 'i_progress_model.dart';
import 'progress.dart';

/// Keeps the best stars earned in each level.
///
/// Strategy pattern: a concrete strategy. Only a variant whose score is its
/// stars (Fit, FIT-14) creates this model, so it reads the result's score
/// as the stars and keeps them under the result's level id, whatever that
/// id is. The high score is left alone.
final class LevelStarsProgress implements IProgressModel {
  /// Creates the model.
  const LevelStarsProgress();

  @override
  Progress record(Progress saved, GameResult result) {
    final stars = result.score;
    if (stars <= saved.starsFor(result.levelId)) return saved;
    return saved.withStars(result.levelId, stars);
  }
}
