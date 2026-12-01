import '../i_use_case.dart';
import '../ports/i_leaderboard_reader.dart';
import '../ports/leaderboard.dart';
import '../ports/remote_result.dart';
import 'leaderboard_request.dart';

/// Reads the top players of a game, overall or in one level (API-03), for
/// the leaderboard screens.
///
/// One class for every game: the request names the game and the level. It
/// needs no player signed in, and it has no local logic: the backend ranks,
/// and a failure (offline) is given back as the [RemoteResult]'s failure.
final class ReadLeaderboardUseCase
    implements IUseCase<LeaderboardRequest, RemoteResult<Leaderboard>> {
  /// Creates the use case, reading through [_reader].
  const ReadLeaderboardUseCase(this._reader);

  final ILeaderboardReader _reader;

  @override
  Future<RemoteResult<Leaderboard>> execute(LeaderboardRequest input) =>
      _reader.read(input.gameId, input.levelId, input.limit);
}
