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

    test('should_count_time_since_the_first_resume_when_running', () {
      // Arrange
      final clock = FakeClock()..time = const Duration(seconds: 10);
      final timer = MatchTimer(clock)..resume();

      // Act
      clock.time = const Duration(seconds: 14);

      // Assert
      expect(timer.elapsed, const Duration(seconds: 4));
    });

    test('should_exclude_paused_time_when_resumed', () {
      // Arrange
      final clock = FakeClock();
      final timer = MatchTimer(clock)..resume();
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
      final timer = MatchTimer(clock)..resume();
      clock.time = const Duration(seconds: 3);
      timer.pause();

      // Act
      clock.time = const Duration(seconds: 30);

      // Assert
      expect(timer.elapsed, const Duration(seconds: 3));
    });

    test('should_start_from_zero_when_resumed_without_a_start', () {
      // Rule: FIT-11.
      // Arrange
      final clock = FakeClock()..time = const Duration(seconds: 10);
      final timer = MatchTimer(clock);

      // Act
      timer.resume();
      clock.time = const Duration(seconds: 13);

      // Assert
      expect(timer.elapsed, const Duration(seconds: 3));
    });

    test('should_change_nothing_when_resumed_twice', () {
      // Rule: FIT-11.
      // Arrange
      final clock = FakeClock();
      final timer = MatchTimer(clock)..resume();
      clock.time = const Duration(seconds: 4);

      // Act
      timer.resume();
      clock.time = const Duration(seconds: 6);

      // Assert: the second resume did not restart the count.
      expect(timer.elapsed, const Duration(seconds: 6));
    });

    test('should_change_nothing_when_paused_twice', () {
      // Rule: FIT-11.
      // Arrange
      final clock = FakeClock();
      final timer = MatchTimer(clock)..resume();
      clock.time = const Duration(seconds: 5);
      timer.pause();
      clock.time = const Duration(seconds: 9);

      // Act
      timer.pause();
      clock.time = const Duration(seconds: 20);

      // Assert: the second pause neither added nor lost time.
      expect(timer.elapsed, const Duration(seconds: 5));
    });

    test('should_start_from_the_given_time_when_created_with_one', () {
      // Arrange
      final clock = FakeClock()..time = const Duration(seconds: 3);
      final timer = MatchTimer(clock, elapsed: const Duration(seconds: 40))
        ..resume();

      // Act
      clock.time = const Duration(seconds: 5);

      // Assert
      expect(timer.elapsed, const Duration(seconds: 42));
    });

    test(
      'should_throw_an_argument_error_when_created_with_a_negative_time',
      () {
        // Arrange
        final clock = FakeClock();

        // Act
        void create() =>
            MatchTimer(clock, elapsed: const Duration(seconds: -1));

        // Assert
        expect(create, throwsArgumentError);
      },
    );
  });
}
