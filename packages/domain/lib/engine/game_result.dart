import 'level_id.dart';

/// The result of one finished play: what the player scored and how it ended.
///
/// The rules build it when a move ends the match (`IGameRules.conclude`),
/// since they decide the outcome and know the variant's own facts (a Fit
/// level's id and stars); the engine announces it with `MatchWon` or
/// `MatchLost`, for the layers that save progress and scores.
final class GameResult {
  /// Creates the result.
  const GameResult(
    this.score,
    this.won,
    this.elapsed, {
    this.levelId = LevelId.none,
    this.stars = 0,
  });

  /// The final score.
  final int score;

  /// Whether the match was won.
  final bool won;

  /// The playing time.
  final Duration elapsed;

  /// The level played; [LevelId.none] for a variant without levels.
  final LevelId levelId;

  /// The stars earned, for variants that award them.
  final int stars;
}
