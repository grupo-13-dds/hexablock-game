import '../engine/game_result.dart';
import 'i_progress_model.dart';

/// Ranks the plays of one level of a game whose score is its stars (Fit,
/// FIT-14): more stars win, and with the same stars, less time wins.
///
/// Strategy pattern: a concrete strategy. The time is the play's playing
/// time, paused time excluded (FIT-11).
final class LevelStarsProgress implements IProgressModel {
  /// Creates the model.
  const LevelStarsProgress();

  @override
  bool beats(GameResult candidate, GameResult best) =>
      candidate.score > best.score ||
      (candidate.score == best.score && candidate.elapsed < best.elapsed);
}
