import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/progress.dart';

/// Keeps the saved progress of each game between plays.
///
/// A port: the adapters layer implements it (local storage, the backend), so
/// changing where progress lives changes no use case (DIP, §3.2).
abstract interface class IProgressRepository {
  /// The saved progress of [gameId]; an empty [Progress] when there is none.
  Future<Progress> load(GameId gameId);

  /// Saves [progress] as the progress of [gameId].
  Future<void> save(GameId gameId, Progress progress);
}
