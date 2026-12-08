import 'package:application/ports/access_token.dart';
import 'package:application/ports/remote_failure.dart';
import 'package:application/ports/remote_failure_kind.dart';
import 'package:application/ports/remote_result.dart';
import 'package:application/ports/signed_in_player.dart';
import 'package:test/test.dart';

void main() {
  group('RemoteResult', () {
    test('should_run_on_success_when_the_call_answered', () {
      // Rule: API-06.
      // Arrange
      final result = RemoteResult.success(42);

      // Act
      final read = result.fold(
        onSuccess: (value) => 'got $value',
        onFailure: (failure) => failure.code,
      );

      // Assert
      expect(read, 'got 42');
      expect(result.succeeded, isTrue);
    });

    test('should_run_on_failure_when_the_call_failed', () {
      // Rule: API-06.
      // Arrange
      final result = RemoteResult<int>.failure(
        const RemoteFailure.notSignedIn(),
      );

      // Act
      final read = result.fold(
        onSuccess: (value) => 'got $value',
        onFailure: (failure) => failure.code,
      );

      // Assert
      expect(read, 'NOT_SIGNED_IN');
      expect(result.succeeded, isFalse);
    });
  });

  group('RemoteFailure', () {
    test('should_be_unauthenticated_when_nobody_signed_in', () {
      // Rule: API-06.
      // Act
      const failure = RemoteFailure.notSignedIn();

      // Assert
      expect(failure.kind, RemoteFailureKind.unauthenticated);
    });
  });

  group('RemoteFailure', () {
    test('should_leave_the_message_out_when_a_failure_is_logged', () {
      // Rule: API-06.
      // Arrange: what LoggedUseCase prints after a refused registration.
      final result = RemoteResult<Object>.failure(
        const RemoteFailure(
          RemoteFailureKind.rejected,
          code: 'EMAIL_TAKEN',
          message: 'ana@example.com is already registered',
        ),
      );

      // Act
      final text = '$result';

      // Assert
      expect(text, contains('EMAIL_TAKEN'));
      expect(text, isNot(contains('ana@example.com')));
    });
  });

  group('AccessToken', () {
    test('should_refuse_an_empty_value_when_created', () {
      // Rule: API-06.
      // Act and Assert
      expect(() => AccessToken('  ', DateTime.utc(2026)), throwsArgumentError);
    });

    test('should_hide_its_value_when_printed', () {
      // Rule: API-06.
      // Arrange
      final token = AccessToken('secret-jwt', DateTime.utc(2026));

      // Act
      final text = token.toString();

      // Assert
      expect(text, isNot(contains('secret-jwt')));
    });

    test('should_hide_its_value_when_a_sign_in_result_is_logged', () {
      // Rule: API-06.
      // Arrange: what LoggedUseCase prints after a sign-in.
      final result = RemoteResult.success(
        SignedInPlayer(
          playerId: 'p1',
          username: 'ana',
          token: AccessToken('secret-jwt', DateTime.utc(2026)),
        ),
      );

      // Act
      final text = '$result';

      // Assert
      expect(text, isNot(contains('secret-jwt')));
    });

    test('should_name_no_one_when_a_sign_in_result_is_logged', () {
      // Rule: API-06.
      // Arrange: what LoggedUseCase prints after a sign-in.
      final result = RemoteResult.success(
        SignedInPlayer(
          playerId: 'player-41',
          username: 'ana',
          token: AccessToken('secret-jwt', DateTime.utc(2026)),
        ),
      );

      // Act
      final text = '$result';

      // Assert
      expect(text, allOf(isNot(contains('player-41')), isNot(contains('ana'))));
    });
  });
}
