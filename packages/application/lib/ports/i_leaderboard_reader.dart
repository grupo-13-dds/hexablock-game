import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';

import 'leaderboard.dart';
import 'remote_result.dart';

/// The remote service that ranks the players of each game.
///
/// Port: the application layer declares it, and an adapter implements it
/// (the backend's `/leaderboard` routes over HTTP, which need no player).
abstract interface class ILeaderboardReader {
  /// The first [limit] players of [gameId]: overall when [levelId] is
  /// `LevelId.none`, in that level otherwise.
  Future<RemoteResult<Leaderboard>> read(
    GameId gameId,
    LevelId levelId,
    int limit,
  );
}
