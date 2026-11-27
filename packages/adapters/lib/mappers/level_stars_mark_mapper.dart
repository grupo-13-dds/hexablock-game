import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';

import 'i_mark_mapper.dart';

/// The marks of a game whose score is a level's stars (Fit, FIT-14):
/// `{levelId, metrics: {stars, elapsedMs}}`.
///
/// The playing time travels in whole milliseconds, paused time excluded
/// (FIT-11), so the backend breaks a tie in stars as `LevelStarsProgress`
/// does. A Fit level cannot be lost, so a best read back is a won play. The
/// backend accepts a mark without `elapsedMs`; this client always sends it,
/// and it does not read a best without it, since it cannot rank one.
final class LevelStarsMarkMapper implements IMarkMapper {
  /// Creates the mapper.
  const LevelStarsMarkMapper();

  @override
  Map<String, Object> toMark(GameResult best) => {
    'levelId': best.levelId.value,
    'metrics': {'stars': best.score, 'elapsedMs': best.elapsed.inMilliseconds},
  };

  @override
  GameResult fromMetrics(LevelId levelId, Object? metrics) => switch (metrics) {
    {'stars': final int stars, 'elapsedMs': final int elapsedMs} => GameResult(
      stars,
      true,
      Duration(milliseconds: elapsedMs),
      levelId: levelId,
    ),
    _ => throw FormatException('Not a level-stars mark', metrics),
  };
}
