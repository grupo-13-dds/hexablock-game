import 'package:application/ports/i_leaderboard_reader.dart';
import 'package:application/ports/leaderboard.dart';
import 'package:application/ports/leaderboard_entry.dart';
import 'package:application/ports/remote_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';

import '../mappers/i_mark_mapper.dart';
import 'backend_api.dart';

/// Reads one game's leaderboards from the backend's public routes:
/// `GET /games/:gameId/leaderboard` overall, and
/// `GET /games/:gameId/levels/:levelId/leaderboard` for one level.
///
/// Adapter pattern: the adapter. The backend's API ([BackendApi]) is the
/// adaptee and the application's [ILeaderboardReader] the target. `main`
/// builds one reader per game with that game's [IMarkMapper], which turns
/// each row's metrics into the `GameResult` the screens show. A row the
/// mapper cannot read is left out; the others keep their positions.
final class HttpLeaderboardReader implements ILeaderboardReader {
  /// Creates the reader, calling [_api] and reading metrics with [_mapper].
  const HttpLeaderboardReader(this._api, this._mapper);

  final BackendApi _api;
  final IMarkMapper _mapper;

  @override
  Future<RemoteResult<Leaderboard>> read(
    GameId gameId,
    LevelId levelId,
    int limit,
  ) async {
    final path = levelId == LevelId.none
        ? ['games', gameId.value, 'leaderboard']
        : ['games', gameId.value, 'levels', levelId.value, 'leaderboard'];
    final answer = await _api.get(path, query: {'limit': '$limit'});
    return answer.fold(
      onSuccess: (body) => switch (body) {
        {'entries': final List<Object?> entries} => RemoteResult.success(
          Leaderboard(
            gameId: gameId,
            levelId: levelId,
            entries: [
              for (final entry in entries) ..._readable(entry, levelId),
            ],
          ),
        ),
        _ => _api.unreadable('a leaderboard'),
      },
      onFailure: RemoteResult.failure,
    );
  }

  /// [entry] as a row, or nothing when it is not one this game can read.
  List<LeaderboardEntry> _readable(Object? entry, LevelId levelId) {
    try {
      return switch (entry) {
        {
          'position': final int position,
          'username': final String username,
          'metrics': final metrics,
          'achievedAt': final String achievedAt,
        } =>
          [
            LeaderboardEntry(
              position: position,
              username: username,
              best: _mapper.fromMetrics(levelId, metrics),
              achievedAt: DateTime.parse(achievedAt),
            ),
          ],
        _ => const [],
      };
    } on FormatException {
      return const [];
    }
  }
}
