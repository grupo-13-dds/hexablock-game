import 'package:adapters/logging/observer_failure_logger.dart';
import 'package:application/ports/i_logger.dart';
import 'package:domain/engine/events/listener_failed.dart';
import 'package:domain/engine/events/match_started.dart';
import 'package:test/test.dart';

/// Keeps every line written.
final class _FakeLogger implements ILogger {
  final List<String> lines = [];

  @override
  void log(String message) => lines.add(message);
}

void main() {
  group('ObserverFailureLogger', () {
    test(
      'should_log_the_event_and_error_kind_but_not_its_text_when_one_fails',
      () {
        // Rule: PAT-10.
        // Arrange
        final logger = _FakeLogger();
        final failure = ListenerFailed(
          StateError('secret'),
          StackTrace.empty,
          const MatchStarted(),
        );

        // Act
        ObserverFailureLogger(logger).onEvent(failure);

        // Assert
        expect(logger.lines.single, contains('MatchStarted'));
        expect(logger.lines.single, contains('StateError'));
        expect(logger.lines.single, isNot(contains('secret')));
      },
    );
  });
}
