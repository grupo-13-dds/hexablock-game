import 'package:application/use_cases/load_progress_use_case.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/progress.dart';
import 'package:test/test.dart';

import '../support/fake_progress_repository.dart';

void main() {
  group('LoadProgressUseCase', () {
    test('should_give_an_empty_progress_when_nothing_was_saved', () async {
      // Rule: APP-09.
      // Arrange
      final load = LoadProgressUseCase(FakeProgressRepository());

      // Act
      final progress = await load.execute(const GameId('merge'));

      // Assert: no score, no stars.
      expect(progress.highScore, 0);
      expect(progress.starsByLevel, isEmpty);
    });

    test('should_give_the_saved_progress_of_that_game_only', () async {
      // Rule: APP-09.
      // Arrange: Fit and Lines each saved their own progress.
      final level = LevelId('fit-01');
      final repository = FakeProgressRepository();
      await repository.save(
        const GameId('fit'),
        Progress(starsByLevel: {level: 2}),
      );
      await repository.save(const GameId('lines'), Progress(highScore: 400));
      final load = LoadProgressUseCase(repository);

      // Act
      final fit = await load.execute(const GameId('fit'));
      final lines = await load.execute(const GameId('lines'));

      // Assert
      expect(fit.starsFor(level), 2);
      expect(fit.highScore, 0);
      expect(lines.highScore, 400);
      expect(lines.starsByLevel, isEmpty);
    });
  });
}
