import 'package:adapters/clock/stopwatch_clock.dart';
import 'package:test/test.dart';

void main() {
  group('StopwatchClock', () {
    test('should_never_go_back_when_read_twice', () {
      // Arrange
      final clock = StopwatchClock();
      final first = clock.now();

      // Act
      final second = clock.now();

      // Assert
      expect(second, greaterThanOrEqualTo(first));
    });

    test('should_move_forward_when_time_passes', () async {
      // Arrange
      final clock = StopwatchClock();
      final before = clock.now();

      // Act
      await Future<void>.delayed(const Duration(milliseconds: 20));

      // Assert
      expect(clock.now(), greaterThan(before));
    });
  });
}
