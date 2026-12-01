import 'package:application/ports/access_token.dart';
import 'package:application/ports/remote_failure.dart';
import 'package:application/ports/remote_failure_kind.dart';
import 'package:application/ports/remote_result.dart';
import 'package:test/test.dart';

void main() {
  group('RemoteResult', () {
    test('should_run_on_success_when_the_call_answered', () {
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
      // Act
      const failure = RemoteFailure.notSignedIn();

      // Assert
      expect(failure.kind, RemoteFailureKind.unauthenticated);
    });
  });

  group('AccessToken', () {
    test('should_be_absent_when_it_is_none', () {
      // Act
      final token = AccessToken.none;

      // Assert
      expect(token.isPresent, isFalse);
    });

    test('should_refuse_an_empty_value_when_created', () {
      // Act and Assert
      expect(() => AccessToken('  ', DateTime.utc(2026)), throwsArgumentError);
    });

    test('should_hide_its_value_when_printed', () {
      // Arrange
      final token = AccessToken('secret-jwt', DateTime.utc(2026));

      // Act
      final text = token.toString();

      // Assert
      expect(text, isNot(contains('secret-jwt')));
    });
  });
}
