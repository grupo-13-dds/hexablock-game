import 'package:application/application.dart';
import 'package:test/test.dart';

import '../support/fake_game.dart';

final class FakeLogger implements ILogger {
  final List<String> lines = [];
  final List<Object> errors = [];

  @override
  void info(String message) => lines.add(message);

  @override
  void error(String message, Object error) {
    lines.add(message);
    errors.add(error);
  }
}

/// Doubles its input after the clock moves 15 ms, or throws [failure].
final class FakeDoublingUseCase implements IUseCase<int, int> {
  FakeDoublingUseCase(this.clock);

  final FakeClock clock;
  Object? failure;
  int calls = 0;

  @override
  Future<int> execute(int input) async {
    calls++;
    clock.time += const Duration(milliseconds: 15);
    final error = failure;
    if (error != null) throw error;
    return input * 2;
  }
}

void main() {
  group('LoggingUseCaseDecorator', () {
    test('should_return_the_inner_output_when_it_wraps_a_use_case', () async {
      // Arrange
      final clock = FakeClock();
      final decorator = LoggingUseCaseDecorator<int, int>(
        FakeDoublingUseCase(clock),
        logger: FakeLogger(),
        clock: clock,
        name: 'Double',
      );

      // Act
      final output = await decorator.execute(21);

      // Assert
      expect(output, 42);
    });

    test(
      'should_log_input_output_and_duration_when_the_use_case_succeeds',
      () async {
        // Arrange
        final clock = FakeClock();
        final logger = FakeLogger();
        final decorator = LoggingUseCaseDecorator<int, int>(
          FakeDoublingUseCase(clock),
          logger: logger,
          clock: clock,
          name: 'Double',
        );

        // Act
        await decorator.execute(21);

        // Assert
        expect(logger.lines, ['Double <- 21', 'Double -> 42 (15 ms)']);
      },
    );

    test('should_log_and_rethrow_when_the_use_case_fails', () async {
      // Arrange
      final clock = FakeClock();
      final logger = FakeLogger();
      final failure = StateError('broken');
      final decorator = LoggingUseCaseDecorator<int, int>(
        FakeDoublingUseCase(clock)..failure = failure,
        logger: logger,
        clock: clock,
        name: 'Double',
      );

      // Act
      final running = decorator.execute(21);

      // Assert
      await expectLater(running, throwsStateError);
      expect(
        (logger.lines.last, logger.errors.single),
        ('Double failed (15 ms)', failure),
      );
    });

    test('should_wrap_a_game_use_case_when_it_is_generic', () async {
      // Arrange
      final clock = FakeClock();
      final logger = FakeLogger();
      final session = await startFakeGame(clock: clock);
      final decorator =
          LoggingUseCaseDecorator<
            ApplyMoveRequest<FakeCell, int, FakeState>,
            MoveResponse<FakeState>
          >(
            const ApplyMoveUseCase<FakeCell, int, FakeState>(),
            logger: logger,
            clock: clock,
            name: 'ApplyMove',
          );

      // Act
      final response = await decorator.execute(ApplyMoveRequest(session, 3));

      // Assert
      expect((response.accepted, logger.lines.length), (true, 2));
    });
  });
}
