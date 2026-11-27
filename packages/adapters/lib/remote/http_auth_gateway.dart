import 'package:application/ports/access_token.dart';
import 'package:application/ports/i_auth_gateway.dart';
import 'package:application/ports/remote_result.dart';
import 'package:application/ports/signed_in_player.dart';

import 'backend_api.dart';

/// Registers players and signs them in through the backend's `/auth`
/// routes.
///
/// Adapter pattern: the adapter. The backend's API ([BackendApi]) is the
/// adaptee and the application's [IAuthGateway] the target. Both routes
/// answer the same session, `{accessToken, expiresAt, player: {id,
/// username, role}}`; the role is not kept, since the game has no admin
/// screen.
final class HttpAuthGateway implements IAuthGateway {
  /// Creates the gateway, calling [_api].
  const HttpAuthGateway(this._api);

  final BackendApi _api;

  @override
  Future<RemoteResult<SignedInPlayer>> register({
    required String email,
    required String username,
    required String password,
  }) async => _playerFrom(
    await _api.post(
      ['auth', 'register'],
      {'email': email, 'username': username, 'password': password},
    ),
  );

  @override
  Future<RemoteResult<SignedInPlayer>> login({
    required String email,
    required String password,
  }) async => _playerFrom(
    await _api.post(['auth', 'login'], {'email': email, 'password': password}),
  );

  RemoteResult<SignedInPlayer> _playerFrom(RemoteResult<Object?> answer) =>
      answer.fold(
        onSuccess: (body) => switch (body) {
          {
            'accessToken': final String token,
            'expiresAt': final String expiresAt,
            'player': {'id': final String id, 'username': final String name},
          } =>
            _signedIn(token, expiresAt, id, name),
          _ => _api.unreadable('a session'),
        },
        onFailure: RemoteResult.failure,
      );

  RemoteResult<SignedInPlayer> _signedIn(
    String token,
    String expiresAt,
    String id,
    String username,
  ) {
    final expiry = DateTime.tryParse(expiresAt);
    if (expiry == null || token.trim().isEmpty) {
      return _api.unreadable('a session');
    }
    return RemoteResult.success(
      SignedInPlayer(
        playerId: id,
        username: username,
        token: AccessToken(token, expiry),
      ),
    );
  }
}
