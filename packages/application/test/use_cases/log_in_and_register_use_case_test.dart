import 'package:application/ports/access_token.dart';
import 'package:application/ports/remote_failure.dart';
import 'package:application/ports/remote_failure_kind.dart';
import 'package:application/ports/remote_result.dart';
import 'package:application/ports/signed_in_player.dart';
import 'package:application/use_cases/log_in_request.dart';
import 'package:application/use_cases/log_in_use_case.dart';
import 'package:application/use_cases/register_player_request.dart';
import 'package:application/use_cases/register_player_use_case.dart';
import 'package:test/test.dart';

import '../support/fake_auth_gateway.dart';
import '../support/fake_user_context.dart';

final _token = AccessToken('token-for-player-1', DateTime.utc(2026, 11, 21));
final _ana = SignedInPlayer(
  playerId: 'player-1',
  username: 'ana',
  token: _token,
);
final _ben = SignedInPlayer(
  playerId: 'player-2',
  username: 'ben',
  token: AccessToken('token-for-player-2', DateTime.utc(2026, 11, 20)),
);
const _wrongPassword = RemoteFailure(
  RemoteFailureKind.unauthenticated,
  code: 'INVALID_CREDENTIALS',
  message: 'The email or the password is wrong.',
);
const _login = LogInRequest(email: 'ana@example.com', password: 'secret-123');
const _register = RegisterPlayerRequest(
  email: 'ana@example.com',
  username: 'ana',
  password: 'secret-123',
);

void main() {
  group('LogInUseCase', () {
    test('should_keep_the_player_when_the_login_succeeds', () async {
      // Rule: API-01.
      // Arrange
      final user = FakeUserContext();
      final login = LogInUseCase(
        FakeAuthGateway(RemoteResult.success(_ana)),
        user,
      );

      // Act
      await login.execute(_login);

      // Assert
      expect(user.keptName, 'ana');
    });

    test('should_keep_the_old_player_when_the_login_fails', () async {
      // Rule: API-01.
      // Arrange
      final user = FakeUserContext.keeping(_ben);
      final login = LogInUseCase(
        FakeAuthGateway(RemoteResult.failure(_wrongPassword)),
        user,
      );

      // Act
      final result = await login.execute(_login);

      // Assert
      expect([result.succeeded, user.keptName], [false, 'ben']);
    });

    test('should_give_back_the_failure_when_the_password_is_wrong', () async {
      // Rule: API-01.
      // Arrange
      final login = LogInUseCase(
        FakeAuthGateway(RemoteResult.failure(_wrongPassword)),
        FakeUserContext(),
      );

      // Act
      final result = await login.execute(_login);

      // Assert
      expect(
        result.fold(onSuccess: (_) => '', onFailure: (failure) => failure.code),
        'INVALID_CREDENTIALS',
      );
    });
  });

  group('RegisterPlayerUseCase', () {
    test('should_keep_the_player_when_the_registration_succeeds', () async {
      // Rule: API-01.
      // Arrange
      final user = FakeUserContext();
      final gateway = FakeAuthGateway(RemoteResult.success(_ana));
      final register = RegisterPlayerUseCase(gateway, user);

      // Act
      final result = await register.execute(_register);

      // Assert
      expect(
        [
          result.fold(
            onSuccess: (player) => player.username,
            onFailure: (_) => '',
          ),
          user.keptName,
          gateway.emails,
        ],
        [
          'ana',
          'ana',
          ['ana@example.com'],
        ],
      );
    });

    test('should_keep_no_player_when_the_email_is_taken', () async {
      // Rule: API-01.
      // Arrange
      final user = FakeUserContext();
      final register = RegisterPlayerUseCase(
        FakeAuthGateway(
          RemoteResult.failure(
            const RemoteFailure(
              RemoteFailureKind.rejected,
              code: 'EMAIL_ALREADY_REGISTERED',
              message: 'This email is already registered.',
            ),
          ),
        ),
        user,
      );

      // Act
      await register.execute(_register);

      // Assert
      expect(user.keptName, 'none');
    });
  });
}
