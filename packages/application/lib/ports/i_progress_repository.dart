import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/progress.dart';

/// Where each game's progress is kept between plays (APP-09): its high score
/// and its best stars per level.
///
/// Port: the application layer declares it, and an adapter implements it
/// (local storage on the device, or memory in tests), so the use cases never
/// know where the progress lives. Each game keeps its own progress, under
/// its `GameId`.
abstract interface class IProgressRepository {
  /// The progress saved for [gameId]; an empty `Progress` (no score, no
  /// stars) when nothing was saved for it yet.
  Future<Progress> load(GameId gameId);

  /// Saves [progress] as the progress of [gameId], replacing what was there.
  Future<void> save(GameId gameId, Progress progress);
}
