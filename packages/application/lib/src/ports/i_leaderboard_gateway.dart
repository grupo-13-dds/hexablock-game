import 'package:domain/shared/game_id.dart';

/// Sends scores to the global leaderboard.
///
/// A port: the adapters layer implements it with the backend's REST API.
abstract interface class ILeaderboardGateway {
  /// Submits [score] for [gameId] and, in variants with levels, [levelId].
  Future<void> submit(GameId gameId, String? levelId, int score);
}
