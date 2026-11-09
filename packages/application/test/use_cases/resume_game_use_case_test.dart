import 'package:application/application.dart';
import 'package:test/test.dart';

import '../support/fake_game.dart';

void main() {
  group('ResumeGameUseCase', () {
    test('should_resume_the_match_when_it_is_paused', () async {
      // Arrange
      final session = await startFakeGame();
      await const PauseGameUseCase<FakeCell, int, FakeState>().execute(
        SessionRequest(session),
      );
      const useCase = ResumeGameUseCase<FakeCell, int, FakeState>();

      // Act
      final response = await useCase.execute(SessionRequest(session));

      // Assert
      expect((response.accepted, response.phase), (true, 'playing'));
    });

    test('should_refuse_when_the_match_is_not_paused', () async {
      // Arrange
      final session = await startFakeGame();
      const useCase = ResumeGameUseCase<FakeCell, int, FakeState>();

      // Act
      final response = await useCase.execute(SessionRequest(session));

      // Assert
      expect((response.accepted, response.phase), (false, 'playing'));
    });
  });
}
