import 'package:domain/shared/game_result.dart';
import 'package:domain/shared/high_score_progress.dart';
import 'package:domain/shared/level_stars_progress.dart';
import 'package:domain/shared/progress.dart';
import 'package:test/test.dart';

void main() {
  group('HighScoreProgress', () {
    test('should_raise_the_high_score_when_the_result_beats_it', () {
      // Arrange
      final saved = Progress(highScore: 10);
      const result = GameResult(25, false, Duration(seconds: 30));

      // Act
      final next = const HighScoreProgress().record(saved, result);

      // Assert
      expect(next.highScore, 25);
    });

    test('should_keep_the_high_score_when_the_result_is_lower', () {
      // Arrange
      final saved = Progress(highScore: 40);
      const result = GameResult(25, true, Duration(seconds: 30));

      // Act
      final next = const HighScoreProgress().record(saved, result);

      // Assert
      expect(next.highScore, 40);
    });
  });

  group('LevelStarsProgress', () {
    test('should_keep_the_best_stars_when_a_level_is_replayed', () {
      // Arrange
      final saved = Progress(starsByLevel: {'l1': 3});
      const worse = GameResult(
        5,
        true,
        Duration(seconds: 9),
        levelId: 'l1',
        stars: 2,
      );

      // Act
      final next = const LevelStarsProgress().record(saved, worse);

      // Assert
      expect(next.starsFor('l1'), 3);
    });

    test('should_add_the_level_when_it_was_never_played', () {
      // Arrange
      final saved = Progress(starsByLevel: {'l1': 3});
      const first = GameResult(
        5,
        true,
        Duration(seconds: 9),
        levelId: 'l2',
        stars: 1,
      );

      // Act
      final next = const LevelStarsProgress().record(saved, first);

      // Assert
      expect(next.starsFor('l2'), 1);
      expect(next.starsFor('l1'), 3);
    });

    test('should_leave_the_high_score_unchanged_when_stars_are_recorded', () {
      // Arrange
      final saved = Progress(highScore: 7);
      const result = GameResult(
        99,
        true,
        Duration(seconds: 9),
        levelId: 'l1',
        stars: 3,
      );

      // Act
      final next = const LevelStarsProgress().record(saved, result);

      // Assert
      expect(next.highScore, 7);
      expect(next.starsFor('l1'), 3);
    });

    test('should_raise_the_stars_when_the_result_beats_them', () {
      // Arrange
      final saved = Progress(starsByLevel: {'l1': 1});
      const result = GameResult(
        5,
        true,
        Duration(seconds: 9),
        levelId: 'l1',
        stars: 3,
      );

      // Act
      final next = const LevelStarsProgress().record(saved, result);

      // Assert
      expect(next.starsFor('l1'), 3);
    });

    test('should_change_nothing_when_the_result_has_no_level', () {
      // Arrange
      final saved = Progress(highScore: 7);
      const result = GameResult(50, true, Duration(seconds: 9), stars: 3);

      // Act
      final next = const LevelStarsProgress().record(saved, result);

      // Assert
      expect(next, same(saved));
    });
  });

  group('Progress', () {
    test('should_return_zero_stars_when_the_level_was_never_played', () {
      // Arrange
      final progress = Progress();

      // Act
      final stars = progress.starsFor('x');

      // Assert
      expect(stars, 0);
    });

    test('should_not_change_the_original_when_updated', () {
      // Arrange
      final progress = Progress(highScore: 1);

      // Act
      final updated = progress.withHighScore(5).withStars('a', 2);

      // Assert
      expect(progress.highScore, 1);
      expect(progress.starsFor('a'), 0);
      expect(updated.highScore, 5);
      expect(updated.starsFor('a'), 2);
    });

    test('should_expose_an_unmodifiable_map_when_stars_are_read', () {
      // Arrange
      final source = {'a': 1};
      final progress = Progress(starsByLevel: source);

      // Act
      source['a'] = 3;

      // Assert
      expect(progress.starsFor('a'), 1);
      expect(() => progress.starsByLevel['a'] = 3, throwsUnsupportedError);
    });
  });

  group('GameResult', () {
    test('should_expose_every_field_when_created', () {
      // Arrange / Act
      const result = GameResult(
        12,
        true,
        Duration(seconds: 4),
        levelId: 'l9',
        stars: 2,
      );

      // Assert
      expect(result.score, 12);
      expect(result.won, isTrue);
      expect(result.elapsed, const Duration(seconds: 4));
      expect(result.levelId, 'l9');
      expect(result.stars, 2);
    });

    test('should_default_to_no_level_and_no_stars_when_not_given', () {
      // Arrange / Act
      const result = GameResult(0, false, Duration.zero);

      // Assert
      expect(result.levelId, isNull);
      expect(result.stars, 0);
    });
  });
}
