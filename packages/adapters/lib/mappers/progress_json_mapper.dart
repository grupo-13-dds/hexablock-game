import 'dart:convert';

import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/progress.dart';

/// Turns a game's [Progress] into JSON text and back (ARC-04).
///
/// The domain knows no JSON (AGENTS.md, rule 1), so the format lives here
/// and nowhere else. Every field of each best `GameResult` is kept, so a
/// progress read back ranks plays exactly as before:
///
/// ```json
/// {"bests": [{"levelId": "fit-01", "score": 2, "won": true, "elapsedMs": 41200}]}
/// ```
///
/// A best of no level (`LevelId.none`, the high score of Lines and Merge)
/// is written with an empty `levelId`. Time is kept in whole milliseconds,
/// the unit the backend's marks use.
final class ProgressJsonMapper {
  /// Creates the mapper.
  const ProgressJsonMapper();

  /// [progress] as JSON text.
  String toJson(Progress progress) => jsonEncode({
    'bests': [
      for (final best in progress.bests.values)
        {
          'levelId': best.levelId.value,
          'score': best.score,
          'won': best.won,
          'elapsedMs': best.elapsed.inMilliseconds,
        },
    ],
  });

  /// The progress written in [text].
  ///
  /// Throws [FormatException] when [text] is not JSON or not a progress
  /// written by [toJson].
  Progress fromJson(String text) => switch (jsonDecode(text)) {
    {'bests': final List<Object?> bests} => Progress(
      bests: {for (final best in bests.map(_resultFrom)) best.levelId: best},
    ),
    _ => throw FormatException('Not a saved progress', text),
  };

  GameResult _resultFrom(Object? best) => switch (best) {
    {
      'levelId': final String levelId,
      'score': final int score,
      'won': final bool won,
      'elapsedMs': final int elapsedMs,
    } =>
      GameResult(
        score,
        won,
        Duration(milliseconds: elapsedMs),
        levelId: _levelIdFrom(levelId),
      ),
    _ => throw FormatException('Not a saved play', best),
  };

  LevelId _levelIdFrom(String value) =>
      value.isEmpty ? LevelId.none : LevelId(value);
}
