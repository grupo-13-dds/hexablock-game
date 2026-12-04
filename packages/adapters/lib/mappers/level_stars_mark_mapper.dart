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
/// and it does not read a best without it, since it cannot rank one, nor a
/// negative number of stars or milliseconds. A mark without a level is not
/// written (`ArgumentError`): the backend would refuse it. Nor is one read
/// (`FormatException`), so the sync leaves it out and a best with no level
/// never reaches the saved progress, where every later sync would refuse to
/// write it.
final class LevelStarsMarkMapper implements IMarkMapper {
  /// Creates the mapper.
  const LevelStarsMarkMapper();

  @override
  Map<String, Object> toMark(GameResult best) {
    if (best.levelId == LevelId.none) {
      throw ArgumentError.value(
        best.levelId,
        'best',
        'a level mark needs the level it was played on',
      );
    }
    return {
      'levelId': best.levelId.value,
      'metrics': {
        'stars': best.score,
        'elapsedMs': best.elapsed.inMilliseconds,
      },
    };
  }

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
