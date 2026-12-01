import 'remote_result.dart';
import 'signed_in_player.dart';

/// The remote service that registers players and signs them in.
///
/// Port: the application layer declares it, and an adapter implements it
/// (the backend's `/auth` routes over HTTP), so the use cases never know
/// how a player is signed in. A failure is a [RemoteResult], never an
/// exception: a wrong password is `unauthenticated`, an email already
/// registered is `rejected`, no connection is `offline`.
abstract interface class IAuthGateway {
  /// Registers a new player and signs them in.
  Future<RemoteResult<SignedInPlayer>> register({
    required String email,
    required String username,
    required String password,
  });

  /// Signs in the player registered with [email] and [password].
  Future<RemoteResult<SignedInPlayer>> login({
    required String email,
    required String password,
  });
}
