import 'dart:convert';

import 'package:application/ports/i_level_gateway.dart';
import 'package:application/ports/level_file.dart';
import 'package:application/ports/remote_result.dart';
import 'package:domain/shared/game_id.dart';

import '../mappers/i_level_json_mapper.dart';
import '../repositories/json_level_catalog.dart';
import 'backend_api.dart';

/// Reads one level-based game's levels from the backend's public
/// `GET /games/:gameId/levels`, and gives them back only when every
/// published level loads and at least one is published (FIT-18).
///
/// Adapter pattern: the adapter. The backend's API ([BackendApi]) is the
/// adaptee and the application's [ILevelGateway] the target. The backend
/// answers `{gameId, latestRevision, levels}`, `levels` being the same
/// level records the app bundles (Q-4); the gateway keeps `levels` as text
/// and `latestRevision` as the [LevelFile]'s revision. Before giving them
/// back it reads them with [JsonLevelCatalog.strict] and the game's
/// [ILevelJsonMapper], so a download with a published level the app cannot
/// play, or with no level to play, is a failure, like an answer of another
/// shape.
///
/// [TLevel] is the game's level type, the mapper's: the gateway checks the
/// levels as the catalog will read them.
final class HttpLevelGateway<TLevel extends Object> implements ILevelGateway {
  /// Creates the gateway for [_gameId], calling [_api] and checking the
  /// levels with [_mapper].
  const HttpLevelGateway(this._api, this._gameId, this._mapper);

  final BackendApi _api;
  final GameId _gameId;
  final ILevelJsonMapper<TLevel> _mapper;

  @override
  Future<RemoteResult<LevelFile>> latest() async {
    final answer = await _api.get(['games', _gameId.value, 'levels']);
    return answer.fold(
      onSuccess: (body) => switch (body) {
        {
          'latestRevision': final int revision,
          'levels': final List<Object?> levels,
        } =>
          _checked(LevelFile(revision, jsonEncode(levels))),
        _ => _api.unreadable('a list of levels'),
      },
      onFailure: RemoteResult.failure,
    );
  }

  RemoteResult<LevelFile> _checked(LevelFile file) {
    try {
      JsonLevelCatalog.strict(file.records, _mapper);
      return RemoteResult.success(file);
    } on FormatException {
      return _api.unreadable('a list of levels that all load');
    }
  }
}
