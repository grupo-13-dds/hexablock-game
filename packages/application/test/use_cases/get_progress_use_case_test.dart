import 'package:application/application.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/progress.dart';
import 'package:test/test.dart';

import '../support/fake_game.dart';

void main() {
  group('GetProgressUseCase', () {
    test('should_return_the_saved_progress_when_the_game_was_played', () async {
      // Arrange
      final repository = FakeProgressRepository()
        ..saved[const GameId('fake')] = Progress(highScore: 30);
      final useCase = GetProgressUseCase(repository);

      // Act
      final progress = await useCase.execute(const GameId('fake'));

      // Assert
      expect(progress.highScore, 30);
    });

    test(
      'should_return_empty_progress_when_the_game_was_never_played',
      () async {
        // Arrange
        final useCase = GetProgressUseCase(FakeProgressRepository());

        // Act
        final progress = await useCase.execute(const GameId('fake'));

        // Assert
        expect(progress.highScore, 0);
        expect(progress.starsByLevel, isEmpty);
      },
    );
  });
}
