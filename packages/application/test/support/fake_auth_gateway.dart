import 'package:application/ports/i_auth_gateway.dart';
import 'package:application/ports/remote_result.dart';
import 'package:application/ports/signed_in_player.dart';

/// An auth service that answers every call with the result it was given,
/// and keeps the emails it was called with.
final class FakeAuthGateway implements IAuthGateway {
  /// Creates the service, answering [answer].
  FakeAuthGateway(this.answer);

  /// What every call answers.
  final RemoteResult<SignedInPlayer> answer;

  /// The emails of the calls, in order.
  final List<String> emails = [];

  @override
  Future<RemoteResult<SignedInPlayer>> login({
    required String email,
    required String password,
  }) async {
    emails.add(email);
    return answer;
  }

  @override
  Future<RemoteResult<SignedInPlayer>> register({
    required String email,
    required String username,
    required String password,
  }) async {
    emails.add(email);
    return answer;
  }
}
