import 'package:domain/shared/game_id.dart';

/// The output of `SyncLeaderboardUseCase`: the entry the leaderboard
/// received.
final class SyncResponse {
  /// Creates the response.
  const SyncResponse(this.gameId, this.score, {this.levelId});

  /// The game of the entry.
  final GameId gameId;

  /// The level of the entry, if any.
  final String? levelId;

  /// The score sent.
  final int score;

  @override
  String toString() =>
      'SyncResponse(${gameId.value}, levelId: $levelId, score: $score)';
}
