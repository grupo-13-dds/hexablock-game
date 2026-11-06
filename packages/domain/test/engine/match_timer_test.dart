import 'package:domain/engine/match_timer.dart';
import 'package:test/test.dart';

import 'fake_game.dart';

void main() {
  group('MatchTimer', () {
    test('should_be_zero_when_not_started', () {
      // Arrange
      final timer = MatchTimer(FakeClock());

      // Act
      final elapsed = timer.elapsed;

      // Assert
      expect(elapsed, Duration.zero);
    });

    test('should_count_time_since_start_when_running', () {
      // Arrange
      final clock = FakeClock()..time = const Duration(seconds: 10);
      final timer = MatchTimer(clock)..start();

      // Act
      clock.time = const Duration(seconds: 14);

      // Assert
      expect(timer.elapsed, const Duration(seconds: 4));
    });

    test('should_exclude_paused_time_when_resumed', () {
      // Arrange
      final clock = FakeClock();
      final timer = MatchTimer(clock)..start();
      clock.time = const Duration(seconds: 3);
      timer.pause();
      clock.time = const Duration(seconds: 100);

      // Act
      timer.resume();
      clock.time = const Duration(seconds: 102);

      // Assert
      expect(timer.elapsed, const Duration(seconds: 5));
    });

    test('should_hold_the_value_when_paused', () {
      // Arrange
      final clock = FakeClock();
      final timer = MatchTimer(clock)..start();
      clock.time = const Duration(seconds: 3);
      timer.pause();

      // Act
      clock.time = const Duration(seconds: 30);

      // Assert
      expect(timer.elapsed, const Duration(seconds: 3));
    });
  });
}
