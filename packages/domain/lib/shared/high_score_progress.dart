import '../engine/game_result.dart';
import 'i_progress_model.dart';
import 'progress.dart';

/// Keeps the best score.
///
/// Strategy pattern: a concrete strategy.
final class HighScoreProgress implements IProgressModel {
  /// Creates the model.
  const HighScoreProgress();

  @override
  Progress record(Progress saved, GameResult result) =>
      result.score > saved.highScore
      ? saved.withHighScore(result.score)
      : saved;
}
