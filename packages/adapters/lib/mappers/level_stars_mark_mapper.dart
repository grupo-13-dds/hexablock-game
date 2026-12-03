import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/optional.dart';

import 'i_mark_mapper.dart';

/// The marks of a game whose score is a level's stars (Fit, FIT-14):
/// `{levelId, metrics: {stars, elapsedMs}}`.
///
/// The playing time travels in whole milliseconds, paused time excluded
/// (FIT-11), so the backend breaks a tie in stars as `LevelStarsProgress`
/// does. A Fit level cannot be lost, so a best read back is a won play. The
/// backend accepts a mark without `elapsedMs`; this client always sends it,
/// and it does not read a best without it, since it cannot rank one, nor a
/// negative number of stars or milliseconds. A best without a level gives
/// no mark, since the backend would refuse it, so the sync leaves it out.
/// Nor is one read (`FormatException`), so a best with no level never comes
/// into the saved progress from the backend.
final class LevelStarsMarkMapper implements IMarkMapper {
  /// Creates the mapper.
  const LevelStarsMarkMapper();

  @override
  Optional<Map<String, Object>> toMark(GameResult best) =>
      best.levelId == LevelId.none
      ? const Optional.none()
      : Optional.of({
          'levelId': best.levelId.value,
          'metrics': {
            'stars': best.score,
            'elapsedMs': best.elapsed.inMilliseconds,
          },
        });

  @override
  GameResult fromMetrics(LevelId levelId, Object? metrics) => switch (metrics) {
    _ when levelId == LevelId.none => throw FormatException(
      'A level-stars mark needs its level',
      metrics,
    ),
    {'stars': final int stars, 'elapsedMs': final int elapsedMs}
        when stars >= 0 && elapsedMs >= 0 =>
      GameResult(
        stars,
        true,
        Duration(milliseconds: elapsedMs),
        levelId: levelId,
      ),
    _ => throw FormatException('Not a level-stars mark', metrics),
  };
}
