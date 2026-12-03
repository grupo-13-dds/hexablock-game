import 'package:domain/engine/game_result.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/i_progress_model.dart';
import 'package:domain/shared/progress.dart';

import '../i_use_case.dart';
import '../ports/access_token.dart';
import '../ports/i_progress_repository.dart';
import '../ports/i_progress_sync_gateway.dart';
import '../ports/i_token_store.dart';
import '../ports/remote_failure.dart';
import '../ports/remote_failure_kind.dart';
import '../ports/remote_result.dart';
import 'current_progress_request.dart';

/// Sends a game's saved progress to the backend and keeps, on the device,
/// any better play the backend holds (from another device), so both end
/// with the best of each stage (API-02, APP-09).
///
/// One class for every variant, as `SaveProgressUseCase` is: `main` builds
/// one per game with that game's `gameId` and `createProgressModel()`, and
/// the gateway that writes that game's marks. The steps:
///
/// 1. With no player signed in, it fails with `NOT_SIGNED_IN` and calls
///    nothing.
/// 2. It sends every best of the game, every time. The backend keeps a play
///    only when it beats its own, so a retry is harmless and no "already
///    sent" flag is kept.
/// 3. It records each best the backend answers into the progress saved now
///    with the game's model, the same ranking as the backend's, and saves
///    it only when something changed. It does so through the repository's
///    `update`, one step that reads the progress as it is then, so a match
///    saved while the call was out is not lost.
/// 4. When the backend refuses the token (expired, or not its own), it
///    forgets it, so the next calls stop sending a token the backend will
///    refuse. It forgets it only when the token kept is still the one the
///    call sent (the store's `forgetIfKept`, one step): a player who signed in
///    again while the call was out keeps the new token.
///
/// Any failure is given back as the [RemoteResult]'s failure, and the
/// progress on the device stays as it was: playing offline goes on.
final class SyncProgressUseCase
    implements IUseCase<CurrentProgressRequest, RemoteResult<Progress>> {
  /// Creates the use case for [_gameId], reading and saving through
  /// [_repository], signing in with the token [_tokens] keeps, sending
  /// through [_gateway] and ranking plays with [_model].
  const SyncProgressUseCase(
    this._repository,
    this._tokens,
    this._gateway,
    this._gameId,
    this._model,
  );

  final IProgressRepository _repository;
  final ITokenStore _tokens;
  final IProgressSyncGateway _gateway;
  final GameId _gameId;
  final IProgressModel _model;

  @override
  Future<RemoteResult<Progress>> execute(CurrentProgressRequest input) async {
    final token = await _tokens.read();
    return token.fold(
      some: _syncAs,
      none: () async => RemoteResult.failure(const RemoteFailure.notSignedIn()),
    );
  }

  Future<RemoteResult<Progress>> _syncAs(AccessToken token) async {
    final saved = await _repository.load(_gameId);
    final answer = await _gateway.sync(
      _gameId,
      saved.bests.values.toList(),
      token,
    );
    return answer.fold(
      onSuccess: _keepServerBests,
      onFailure: (failure) => _forgetRefusedToken(failure, token),
    );
  }

  Future<RemoteResult<Progress>> _keepServerBests(
    List<GameResult> serverBests,
  ) async {
    // `record` gives back the same progress when the play is not better, and
    // then `update` saves nothing.
    final merged = await _repository.update(
      _gameId,
      (latest) => serverBests.fold(
        latest,
        (progress, best) => progress.record(best, _model),
      ),
    );
    return RemoteResult.success(merged);
  }

  Future<RemoteResult<Progress>> _forgetRefusedToken(
    RemoteFailure failure,
    AccessToken sent,
  ) async {
    if (failure.kind == RemoteFailureKind.unauthenticated) {
      await _tokens.forgetIfKept(sent);
    }
    return RemoteResult.failure(failure);
  }
}
