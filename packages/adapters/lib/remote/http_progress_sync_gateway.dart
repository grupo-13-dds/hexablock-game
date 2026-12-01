import 'package:application/ports/access_token.dart';
import 'package:application/ports/i_logger.dart';
import 'package:application/ports/i_progress_sync_gateway.dart';
import 'package:application/ports/remote_result.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/optional.dart';

import '../mappers/i_mark_mapper.dart';
import 'backend_api.dart';
import 'stage_json.dart';

/// Sends one game's bests to the backend's `POST /games/:gameId/progress/sync`
/// and reads back the bests the backend keeps.
///
/// Adapter pattern: the adapter. The backend's API ([BackendApi]) is the
/// adaptee and the application's [IProgressSyncGateway] the target. Each
/// game writes its marks its own way, so `main` builds one gateway per game
/// with that game's [IMarkMapper]. The contract's rules it follows:
///
/// - at most [maxMarksPerSync] marks per call, so more bests go in several
///   calls, in order, and the last answer holds every best;
/// - a best the mapper cannot write (a Fit best with no level) is left out
///   the same way, so it never stops the sync;
/// - with no best to send it reads `GET /games/:gameId/progress` instead,
///   so a new device still gets the bests played elsewhere;
/// - a best the mapper cannot read (one sent by an older client) is left
///   out, so one odd mark never blocks the rest.
final class HttpProgressSyncGateway implements IProgressSyncGateway {
  /// Creates the gateway, calling [_api] and writing marks with [_mapper].
  const HttpProgressSyncGateway(this._api, this._mapper, this._logger);

  final BackendApi _api;
  final IMarkMapper _mapper;
  final ILogger _logger;

  /// The most marks the backend accepts in one sync.
  static const maxMarksPerSync = 100;

  @override
  Future<RemoteResult<List<GameResult>>> sync(
    GameId gameId,
    List<GameResult> bests,
    AccessToken token,
  ) async {
    final path = ['games', gameId.value, 'progress'];
    final marks = <Map<String, Object>>[];
    for (final best in bests) {
      _writable(best).fold(some: marks.add, none: () {});
    }
    if (marks.isEmpty) return _bestsFrom(await _api.getAs(token, path));
    var answer = await _syncBatch(token, path, marks.take(maxMarksPerSync));
    for (
      var start = maxMarksPerSync;
      start < marks.length && answer.succeeded;
      start += maxMarksPerSync
    ) {
      answer = await _syncBatch(
        token,
        path,
        marks.skip(start).take(maxMarksPerSync),
      );
    }
    return _bestsFrom(answer);
  }

  Future<RemoteResult<Object?>> _syncBatch(
    AccessToken token,
    List<String> path,
    Iterable<Map<String, Object>> batch,
  ) => _api.postAs(token, [...path, 'sync'], {'marks': batch.toList()});

  /// [best] as a mark, or nothing when this game cannot write it (a level
  /// game's best with no level).
  Optional<Map<String, Object>> _writable(GameResult best) {
    try {
      return Optional.of(_mapper.toMark(best));
    } on ArgumentError catch (error) {
      _logger.log(
        'A best was left out of the sync: its mapper refused it '
        '(${error.runtimeType})',
      );
      return const Optional.none();
    }
  }

  RemoteResult<List<GameResult>> _bestsFrom(RemoteResult<Object?> answer) =>
      answer.fold(
        onSuccess: (body) => switch (body) {
          {'bests': final List<Object?> bests} => RemoteResult.success([
            for (final best in bests) ..._readable(best),
          ]),
          _ => _api.unreadable('a progress'),
        },
        onFailure: RemoteResult.failure,
      );

  /// [best] as a play, or nothing when it is not one this game can read.
  List<GameResult> _readable(Object? best) {
    try {
      return switch (best) {
        {'levelId': final levelId, 'metrics': final metrics} => [
          _mapper.fromMetrics(stageFrom(levelId), metrics),
        ],
        _ => const [],
      };
    } on FormatException {
      return const [];
    }
  }
}
