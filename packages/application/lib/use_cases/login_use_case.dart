import '../i_use_case.dart';
import '../ports/i_auth_gateway.dart';
import '../ports/i_token_store.dart';
import '../ports/remote_result.dart';
import '../ports/signed_in_player.dart';
import 'login_request.dart';

/// Signs in a registered player and keeps their token on the device, so the
/// next launches sync their progress without signing in again.
///
/// One class for every game: a player signs in once for the whole suite. A
/// refusal (a wrong password, no connection) is given back as the
/// [RemoteResult]'s failure and keeps the token kept before.
final class LoginUseCase
    implements IUseCase<LoginRequest, RemoteResult<SignedInPlayer>> {
  /// Creates the use case, signing in through [_gateway] and keeping the
  /// token in [_tokens].
  const LoginUseCase(this._gateway, this._tokens);

  final IAuthGateway _gateway;
  final ITokenStore _tokens;

  @override
  Future<RemoteResult<SignedInPlayer>> execute(LoginRequest input) async {
    final result = await _gateway.login(
      email: input.email,
      password: input.password,
    );
    await result.fold<Future<void>>(
      onSuccess: (player) => _tokens.keep(player.token),
      onFailure: (_) async {},
    );
    return result;
  }
}
