import 'package:application/ports/access_token.dart';
import 'package:application/ports/remote_failure.dart';
import 'package:application/ports/remote_failure_kind.dart';
import 'package:application/ports/remote_result.dart';
import 'package:application/ports/signed_in_player.dart';
import 'package:application/use_cases/log_in_request.dart';
import 'package:application/use_cases/sign_in_keeper.dart';
import 'package:application/use_cases/log_in_use_case.dart';
import 'package:application/use_cases/register_player_request.dart';
import 'package:application/use_cases/register_player_use_case.dart';
import 'package:application/ports/i_player_name_store.dart';
import 'package:domain/shared/optional.dart';
import 'package:test/test.dart';

import '../support/fake_auth_gateway.dart';
import '../support/fake_player_name_store.dart';
import '../support/fake_token_store.dart';
import '../support/fake_logger.dart';

final _token = AccessToken('token-for-player-1', DateTime.utc(2026, 11, 21));
final _ana = SignedInPlayer(
  playerId: 'player-1',
  username: 'ana',
  token: _token,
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

final class _FakeNameStoreThatFails implements IPlayerNameStore {
  @override
  Future<Optional<String>> read() async => const Optional.none();

  @override
  Future<void> keep(String username) async =>
      throw StateError('the name cannot be kept');

  @override
  Future<void> clear() async {}
}

void main() {
  group('LogInUseCase', () {
    test('should_keep_the_token_when_the_login_succeeds', () async {
      // Rule: API-01.
      // Arrange
      final tokens = FakeTokenStore();
      final login = LogInUseCase(
        FakeAuthGateway(RemoteResult.success(_ana)),
        SignInKeeper(tokens, FakePlayerNameStore(), FakeLogger()),
      );

      // Act
      await login.execute(_login);

      // Assert
      expect(await tokens.keptValue(), _token.value);
    });

    test('should_keep_the_old_token_when_the_login_fails', () async {
      // Rule: API-01.
      // Arrange
      final old = AccessToken('old-token', DateTime.utc(2026, 11, 30));
      final tokens = FakeTokenStore.keeping(old);
      final login = LogInUseCase(
        FakeAuthGateway(RemoteResult.failure(_wrongPassword)),
        SignInKeeper(tokens, FakePlayerNameStore(), FakeLogger()),
      );

      // Act
      final result = await login.execute(_login);

      // Assert
      expect(result.succeeded, isFalse);
      expect(await tokens.keptValue(), old.value);
    });

    test('should_give_back_the_failure_when_the_password_is_wrong', () async {
      // Rule: API-01.
      // Arrange
      final login = LogInUseCase(
        FakeAuthGateway(RemoteResult.failure(_wrongPassword)),
        SignInKeeper(FakeTokenStore(), FakePlayerNameStore(), FakeLogger()),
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
    test('should_keep_the_token_when_the_registration_succeeds', () async {
      // Rule: API-01.
      // Arrange
      final tokens = FakeTokenStore();
      final gateway = FakeAuthGateway(RemoteResult.success(_ana));
      final register = RegisterPlayerUseCase(
        gateway,
        SignInKeeper(tokens, FakePlayerNameStore(), FakeLogger()),
      );

      // Act
      final result = await register.execute(_register);

      // Assert
      expect(
        result.fold(
          onSuccess: (player) => player.username,
          onFailure: (_) => '',
        ),
        'ana',
      );
      expect(await tokens.keptValue(), _token.value);
      expect(gateway.emails, ['ana@example.com']);
    });

    test('should_keep_no_token_when_the_email_is_taken', () async {
      // Rule: API-01.
      // Arrange
      final tokens = FakeTokenStore();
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
        SignInKeeper(tokens, FakePlayerNameStore(), FakeLogger()),
      );

      // Act
      await register.execute(_register);

      // Assert
      expect(await tokens.keptValue(), 'none');
    });
  });

  group('LogInUseCase and RegisterPlayerUseCase', () {
    test('should_keep_the_username_when_the_login_succeeds', () async {
      // Rule: API-01.
      // Arrange
      final names = FakePlayerNameStore();
      final login = LogInUseCase(
        FakeAuthGateway(RemoteResult.success(_ana)),
        SignInKeeper(FakeTokenStore(), names, FakeLogger()),
      );

      // Act
      await login.execute(_login);

      // Assert
      expect(names.kept, 'ana');
    });

    test('should_keep_the_old_username_when_the_login_fails', () async {
      // Rule: API-01.
      // Arrange
      final names = FakePlayerNameStore.keeping('ben');
      final login = LogInUseCase(
        FakeAuthGateway(RemoteResult.failure(_wrongPassword)),
        SignInKeeper(FakeTokenStore(), names, FakeLogger()),
      );

      // Act
      await login.execute(_login);

      // Assert
      expect(names.kept, 'ben');
    });

    test('should_keep_the_username_when_the_registration_succeeds', () async {
      // Rule: API-01.
      // Arrange
      final names = FakePlayerNameStore();
      final register = RegisterPlayerUseCase(
        FakeAuthGateway(RemoteResult.success(_ana)),
        SignInKeeper(FakeTokenStore(), names, FakeLogger()),
      );

      // Act
      await register.execute(_register);

      // Assert
      expect(names.kept, 'ana');
    });

    test(
      'should_keep_the_old_token_when_the_username_cannot_be_kept',
      () async {
        // Rule: API-01.
        // Arrange
        final old = AccessToken('old-token', DateTime.utc(2026, 11, 30));
        final tokens = FakeTokenStore.keeping(old);
        final login = LogInUseCase(
          FakeAuthGateway(RemoteResult.success(_ana)),
          SignInKeeper(tokens, _FakeNameStoreThatFails(), FakeLogger()),
        );

        // Act
        await expectLater(login.execute(_login), throwsStateError);

        // Assert
        expect(await tokens.keptValue(), old.value);
      },
    );

    test('should_keep_no_token_when_the_name_of_a_new_player_fails', () async {
      // Rule: API-01.
      // Arrange
      final tokens = FakeTokenStore();
      final register = RegisterPlayerUseCase(
        FakeAuthGateway(RemoteResult.success(_ana)),
        SignInKeeper(tokens, _FakeNameStoreThatFails(), FakeLogger()),
      );

      // Act
      await expectLater(register.execute(_register), throwsStateError);

      // Assert
      expect(await tokens.keptValue(), 'none');
    });
  });
}
