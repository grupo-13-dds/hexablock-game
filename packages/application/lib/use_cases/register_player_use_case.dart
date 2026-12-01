import '../i_use_case.dart';
import '../ports/i_auth_gateway.dart';
import '../ports/remote_result.dart';
import '../ports/signed_in_player.dart';
import 'register_player_request.dart';
import 'sign_in_keeper.dart';

/// Registers a new player, who is signed in at once, and keeps their token
/// and username on the device.
///
/// One class for every game: a player registers once for the whole suite.
/// A refusal (an email already registered, no connection) is given back as
/// the [RemoteResult]'s failure and keeps the token kept before. When the username cannot be kept, the token
/// kept before comes back (`SignInKeeper`).
final class RegisterPlayerUseCase
    implements IUseCase<RegisterPlayerRequest, RemoteResult<SignedInPlayer>> {
  /// Creates the use case, registering through [_gateway] and keeping the
  /// player through [_keeper].
  const RegisterPlayerUseCase(this._gateway, this._keeper);

  final IAuthGateway _gateway;
  final SignInKeeper _keeper;

  @override
  Future<RemoteResult<SignedInPlayer>> execute(
    RegisterPlayerRequest input,
  ) async {
    final result = await _gateway.register(
      email: input.email,
      username: input.username,
      password: input.password,
    );
    await result.fold<Future<void>>(
      onSuccess: _keeper.keep,
      onFailure: (_) async {},
    );
    return result;
  }
}
