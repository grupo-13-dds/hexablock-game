import '../i_use_case.dart';
import '../ports/i_auth_gateway.dart';
import '../ports/remote_result.dart';
import '../ports/signed_in_player.dart';
import 'log_in_request.dart';
import 'sign_in_keeper.dart';

/// Signs in a registered player and keeps their token and username on the
/// device, so the next launches name them and sync their progress without
/// signing in again.
///
/// One class for every game: a player signs in once for the whole suite. A
/// refusal (a wrong password, no connection) is given back as the
/// [RemoteResult]'s failure and keeps the token kept before. When the username cannot be kept, the token
/// kept before comes back (`SignInKeeper`).
final class LogInUseCase
    implements IUseCase<LogInRequest, RemoteResult<SignedInPlayer>> {
  /// Creates the use case, signing in through [_gateway] and keeping the
  /// player through [_keeper].
  const LogInUseCase(this._gateway, this._keeper);

  final IAuthGateway _gateway;
  final SignInKeeper _keeper;

  @override
  Future<RemoteResult<SignedInPlayer>> execute(LogInRequest input) async {
    final result = await _gateway.login(
      email: input.email,
      password: input.password,
    );
    await result.fold<Future<void>>(
      onSuccess: _keeper.keep,
      onFailure: (_) async {},
    );
    return result;
  }
}
