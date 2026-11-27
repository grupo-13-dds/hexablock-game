import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';

/// Which leaderboard to read: the game, the level ([levelId] is
/// `LevelId.none` for the whole game) and how many rows.
///
/// Immutable. [limit] defaults to 20, the backend's own default; the
/// backend refuses one below 1 or above 100, and the use case passes the
/// refusal on.
final class LeaderboardRequest {
  /// Creates the request.
  const LeaderboardRequest(
    this.gameId, {
    this.levelId = LevelId.none,
    this.limit = 20,
  });

  /// The game to rank.
  final GameId gameId;

  /// The level to rank; `LevelId.none` for the whole game.
  final LevelId levelId;

  /// How many rows to read.
  final int limit;
}
