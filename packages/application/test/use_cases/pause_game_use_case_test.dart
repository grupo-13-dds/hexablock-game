import 'package:application/application.dart';
import 'package:test/test.dart';

import '../support/fake_game.dart';

void main() {
  group('PauseGameUseCase', () {
    test('should_pause_the_match_when_it_is_playing', () async {
      // Arrange
      final session = await startFakeGame();
      const useCase = PauseGameUseCase<FakeCell, int, FakeState>();

      // Act
      final response = await useCase.execute(SessionRequest(session));

      // Assert
      expect((response.accepted, response.phase), (true, 'paused'));
    });

    test('should_stop_the_timer_when_the_match_is_paused', () async {
      // Arrange
      final clock = FakeClock();
      final session = await startFakeGame(clock: clock);
      clock.time = const Duration(seconds: 5);
      const useCase = PauseGameUseCase<FakeCell, int, FakeState>();
      await useCase.execute(SessionRequest(session));

      // Act
      clock.time = const Duration(seconds: 50);

      // Assert
      expect(session.elapsed, const Duration(seconds: 5));
    });

    test('should_refuse_when_the_match_is_already_paused', () async {
      // Arrange
      final session = await startFakeGame();
      const useCase = PauseGameUseCase<FakeCell, int, FakeState>();
      await useCase.execute(SessionRequest(session));

      // Act
      final response = await useCase.execute(SessionRequest(session));

      // Assert
      expect((response.accepted, response.phase), (false, 'paused'));
    });
  });
}
