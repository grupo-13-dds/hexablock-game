import 'level_id.dart';

/// The result of one finished play: what the player scored and how it ended.
///
/// The rules build it when a move ends the match (`IGameRules.conclude`),
/// since they decide the outcome and know the variant's own facts (a Fit
/// level's id); the session announces it with `MatchWon` or `MatchLost`, for
/// the layers that save progress and scores.
///
/// One shape for every variant, not a generic type: what [score] means is
/// the variant's own, and only the variant's progress model reads it
/// (`IProgressModel`, made by the same factory, which also gives the
/// `gameId` the result is saved under). Lines and Merge score points; Fit's
/// score is its stars (FIT-14). The trade-off: a fifth variant whose result
/// needs a fact other than a score, a level and a time (for example a count
/// of something) adds a field here, an edit to the engine. A generic
/// `GameResult<TState>` carrying the final state would avoid that edit, and
/// the rules (`IGameRules.conclude`) and the factory already have a
/// `TState` to give it. But everything that holds a result would need one
/// too: `MatchWon`, `MatchLost`, `IProgressModel`, `HighScoreProgress` and
/// `LevelStarsProgress` would all become generic, or would read the state
/// back with a type check. One shape keeps those five plain.
final class GameResult {
  /// Creates the result.
  const GameResult(
    this.score,
    this.won,
    this.elapsed, {
    this.levelId = LevelId.none,
  });

  /// The final score, in the variant's own unit: points for Lines and
  /// Merge, stars for Fit (FIT-14).
  final int score;

  /// Whether the match was won.
  final bool won;

  /// The playing time.
  final Duration elapsed;

  /// The level played; [LevelId.none] for a variant without levels.
  final LevelId levelId;

  /// A short line for the log, such as `score 120, won, 83 s` or, for a
  /// level, `score 3, won, 41 s, level fit-2`.
  @override
  String toString() => [
    'score $score',
    if (won) 'won' else 'lost',
    '${elapsed.inSeconds} s',
    if (levelId != LevelId.none) 'level ${levelId.value}',
  ].join(', ');
}
