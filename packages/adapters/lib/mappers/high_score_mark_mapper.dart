import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/optional.dart';

import 'i_mark_mapper.dart';

/// The marks of a game whose one best is its high score (Lines, LIN-12;
/// Merge, MRG-12): `{metrics: {score}}`, with no `levelId`.
///
/// Only the score travels: the backend refuses any other metric for these
/// games, so a best read back has no time and does not say whether it was
/// won. `HighScoreProgress` ranks by the score alone, so nothing it reads
/// is lost. A negative score is not a score, so it is refused.
final class HighScoreMarkMapper implements IMarkMapper {
  /// Creates the mapper.
  const HighScoreMarkMapper();

  @override
  Optional<Map<String, Object>> toMark(GameResult best) => Optional.of({
    'metrics': {'score': best.score},
  });

  @override
  GameResult fromMetrics(LevelId levelId, Object? metrics) => switch (metrics) {
    {'score': final int score} when score >= 0 => GameResult(
      score,
      false,
      Duration.zero,
      levelId: levelId,
    ),
    _ => throw FormatException('Not a high-score mark', metrics),
  };
}
