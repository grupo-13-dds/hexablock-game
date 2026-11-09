import '../i_use_case.dart';
import '../leaderboard/sync_leaderboard_request.dart';
import '../leaderboard/sync_response.dart';
import '../ports/i_leaderboard_gateway.dart';

/// Sends a score to the global leaderboard, by game and level.
///
/// Network failures reach the caller; retrying them belongs to an aspect
/// around this use case (§3.5), not to its code.
final class SyncLeaderboardUseCase
    implements IUseCase<SyncLeaderboardRequest, SyncResponse> {
  /// Creates the use case over the [leaderboard] gateway.
  const SyncLeaderboardUseCase(this._leaderboard);

  final ILeaderboardGateway _leaderboard;

  @override
  Future<SyncResponse> execute(SyncLeaderboardRequest input) async {
    await _leaderboard.submit(input.gameId, input.levelId, input.score);
    return SyncResponse(input.gameId, input.score, levelId: input.levelId);
  }
}
