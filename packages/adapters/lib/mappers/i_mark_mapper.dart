import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/optional.dart';

/// Turns one game's best play into the backend's mark and back (ARC-04).
///
/// The backend ranks each game by its own metrics (`score` for Lines and
/// Merge; `stars` and `elapsedMs` for Fit), and refuses a metric the game
/// does not have, so each game writes its marks its own way. `main` gives
/// each game's gateway that game's mapper, so no code outside `main` asks
/// which game it syncs (AGENTS.md, rule 2).
abstract interface class IMarkMapper {
  /// [best] as a mark of `POST /games/:gameId/progress/sync`:
  /// `{levelId?, metrics: {<name>: <number>}}`, or nothing when the game
  /// cannot write it (a level game's best with no level, which the backend
  /// would refuse).
  Optional<Map<String, Object>> toMark(GameResult best);

  /// The play the backend keeps as [metrics] for the stage [levelId], as a
  /// `GameResult` the game's progress model can rank.
  ///
  /// Throws [FormatException] when [metrics] lacks one of the game's
  /// metrics or holds a negative one.
  GameResult fromMetrics(LevelId levelId, Object? metrics);
}
