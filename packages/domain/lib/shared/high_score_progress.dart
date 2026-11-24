import '../engine/game_result.dart';
import 'i_progress_model.dart';

/// Ranks the plays of a game that keeps a high score (Lines, Merge): a
/// higher score wins (LIN-12, MRG-12).
///
/// Strategy pattern: a concrete strategy.
final class HighScoreProgress implements IProgressModel {
  /// Creates the model.
  const HighScoreProgress();

  @override
  bool beats(GameResult candidate, GameResult best) =>
      candidate.score > best.score;
}
