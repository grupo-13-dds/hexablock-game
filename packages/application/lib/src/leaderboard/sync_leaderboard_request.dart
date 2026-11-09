import 'package:domain/shared/game_id.dart';

/// The input of `SyncLeaderboardUseCase`: the score to send and where it
/// belongs.
final class SyncLeaderboardRequest {
  /// Creates the request to send [score] for [gameId] and [levelId].
  const SyncLeaderboardRequest(this.gameId, this.score, {this.levelId});

  /// The game the score belongs to.
  final GameId gameId;

  /// The level the score belongs to, in variants with levels.
  final String? levelId;

  /// The score to send.
  final int score;

  @override
  String toString() =>
      'SyncLeaderboardRequest(${gameId.value}, levelId: $levelId, '
      'score: $score)';
}
