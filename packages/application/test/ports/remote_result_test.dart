import 'package:application/ports/access_token.dart';
import 'package:application/ports/remote_failure.dart';
import 'package:application/ports/remote_failure_kind.dart';
import 'package:application/ports/remote_result.dart';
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
  });
}
