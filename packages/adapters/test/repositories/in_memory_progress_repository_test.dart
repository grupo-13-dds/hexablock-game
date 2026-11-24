import 'package:adapters/repositories/in_memory_progress_repository.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/progress.dart';
import 'package:test/test.dart';

void main() {
  group('InMemoryProgressRepository', () {
    const lines = GameId('lines');
    const merge = GameId('merge');

    test('should_give_empty_progress_when_the_game_was_never_saved', () async {
      // Arrange
      final repository = InMemoryProgressRepository();

      // Act
      final progress = await repository.load(lines);

      // Assert
      expect(progress.bests, isEmpty);
    });

    test('should_give_back_the_saved_progress_when_loaded', () async {
      // Arrange
      final repository = InMemoryProgressRepository();
      await repository.save(lines, _highScore(1200));

      // Act
      final progress = await repository.load(lines);

      // Assert
      expect(progress.scoreFor(LevelId.none), 1200);
    });

    test('should_keep_each_game_apart_when_two_games_are_saved', () async {
      // Arrange
      final repository = InMemoryProgressRepository();
      await repository.save(lines, _highScore(1200));
      await repository.save(merge, _highScore(512));

      // Act
      final progress = await repository.load(lines);

      // Assert
      expect(progress.scoreFor(LevelId.none), 1200);
    });
  });
}

Progress _highScore(int score) => Progress(
  bests: {LevelId.none: GameResult(score, false, const Duration(seconds: 60))},
);
