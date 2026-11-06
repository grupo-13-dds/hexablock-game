/// The result of one finished play: what the player scored and how it ended.
final class GameResult {
  /// Creates the result.
  const GameResult(
    this.score,
    this.won,
    this.elapsed, {
    this.levelId,
    this.stars = 0,
  });

  /// The final score.
  final int score;

  /// Whether the match was won.
  final bool won;

  /// The playing time.
  final Duration elapsed;

  /// The level played, for variants that have levels.
  final String? levelId;

  /// The stars earned, for variants that award them.
  final int stars;
}
