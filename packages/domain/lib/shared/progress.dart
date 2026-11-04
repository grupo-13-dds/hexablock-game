/// What is kept for a game between plays: the high score and the best stars
/// per level.
///
/// Immutable: updates return a new [Progress].
final class Progress {
  /// Creates a progress with [highScore] and the best stars per level id.
  Progress({this.highScore = 0, Map<String, int> starsByLevel = const {}})
    : starsByLevel = Map.unmodifiable(starsByLevel);

  /// The best score so far.
  final int highScore;

  /// The best stars earned, by level id.
  final Map<String, int> starsByLevel;

  /// The best stars for [levelId]; 0 when it was never played.
  int starsFor(String levelId) => starsByLevel[levelId] ?? 0;

  /// A copy with [highScore] replaced.
  Progress withHighScore(int highScore) =>
      Progress(highScore: highScore, starsByLevel: starsByLevel);

  /// A copy with the stars of [levelId] set to [stars].
  Progress withStars(String levelId, int stars) => Progress(
    highScore: highScore,
    starsByLevel: {...starsByLevel, levelId: stars},
  );
}
