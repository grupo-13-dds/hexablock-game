import 'package:application/use_cases/load_progress_use_case.dart';
import 'package:domain/engine/game_result.dart';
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

      // Assert: no best play at all.
      expect(progress.bests, isEmpty);
      expect(progress.scoreFor(LevelId.none), 0);
    });

    test(
      'should_give_only_that_game_progress_when_several_games_saved_theirs',
      () async {
        // Rule: APP-09.
        // Arrange: Fit and Lines each saved their own progress.
        final level = LevelId('fit-01');
        final repository = FakeProgressRepository();
        await repository.save(
          const GameId('fit'),
          Progress(
            bests: {level: GameResult(2, true, Duration.zero, levelId: level)},
          ),
        );
        await repository.save(
          const GameId('lines'),
          Progress(
            bests: {LevelId.none: const GameResult(400, false, Duration.zero)},
          ),
        );
        final load = LoadProgressUseCase(repository);

        // Act
        final fit = await load.execute(const GameId('fit'));
        final lines = await load.execute(const GameId('lines'));

        // Assert
        expect(fit.scoreFor(level), 2);
        expect(fit.scoreFor(LevelId.none), 0);
        expect(lines.scoreFor(LevelId.none), 400);
        expect(lines.scoreFor(level), 0);
      },
    );
  });
}
