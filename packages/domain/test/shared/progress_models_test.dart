import 'package:domain/engine/game_result.dart';
import 'package:domain/shared/high_score_progress.dart';
import 'package:domain/engine/level_id.dart';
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
      final saved = Progress(starsByLevel: {LevelId('l1'): 3});
      final worse = GameResult(
        2,
        true,
        Duration(seconds: 9),
        levelId: LevelId('l1'),
      );

      // Act
      final next = const LevelStarsProgress().record(saved, worse);

      // Assert
      expect(next.starsFor(LevelId('l1')), 3);
    });

    test('should_add_the_level_when_it_was_never_played', () {
      // Arrange
      final saved = Progress(starsByLevel: {LevelId('l1'): 3});
      final first = GameResult(
        1,
        true,
        Duration(seconds: 9),
        levelId: LevelId('l2'),
      );

      // Act
      final next = const LevelStarsProgress().record(saved, first);

      // Assert
      expect(next.starsFor(LevelId('l2')), 1);
      expect(next.starsFor(LevelId('l1')), 3);
    });

    test('should_leave_the_high_score_unchanged_when_stars_are_recorded', () {
      // Arrange
      final saved = Progress(highScore: 7);
      final result = GameResult(
        3,
        true,
        Duration(seconds: 9),
        levelId: LevelId('l1'),
      );

      // Act
      final next = const LevelStarsProgress().record(saved, result);

      // Assert
      expect(next.highScore, 7);
      expect(next.starsFor(LevelId('l1')), 3);
    });

    test('should_raise_the_stars_when_the_result_beats_them', () {
      // Rule: FIT-14.
      // Arrange: Fit's score is its stars, so a score of 3 is 3 stars.
      final saved = Progress(starsByLevel: {LevelId('l1'): 1});
      final result = GameResult(
        3,
        true,
        Duration(seconds: 9),
        levelId: LevelId('l1'),
      );

      // Act
      final next = const LevelStarsProgress().record(saved, result);

      // Assert
      expect(next.starsFor(LevelId('l1')), 3);
    });

    test('should_keep_the_stars_under_no_level_when_the_result_has_none', () {
      // Arrange
      final saved = Progress(highScore: 7);
      const result = GameResult(3, true, Duration(seconds: 9));

      // Act
      final next = const LevelStarsProgress().record(saved, result);

      // Assert: the model compares nothing with LevelId.none; the stars go
      // under it like under any level.
      expect(next.starsFor(LevelId.none), 3);
      expect(next.highScore, 7);
    });

    test('should_change_nothing_when_the_result_has_no_stars', () {
      // Rule: FIT-14.
      // Arrange: a level not won scores 0, so it has no stars.
      final saved = Progress(highScore: 7);
      const result = GameResult(0, false, Duration(seconds: 9));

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
      final stars = progress.starsFor(LevelId('x'));

      // Assert
      expect(stars, 0);
    });

    test('should_not_change_the_original_when_updated', () {
      // Arrange
      final progress = Progress(highScore: 1);

      // Act
      final updated = progress.withHighScore(5).withStars(LevelId('a'), 2);

      // Assert
      expect(progress.highScore, 1);
      expect(progress.starsFor(LevelId('a')), 0);
      expect(updated.highScore, 5);
      expect(updated.starsFor(LevelId('a')), 2);
    });

    test('should_expose_an_unmodifiable_map_when_stars_are_read', () {
      // Arrange
      final source = {LevelId('a'): 1};
      final progress = Progress(starsByLevel: source);

      // Act
      source[LevelId('a')] = 3;

      // Assert
      expect(progress.starsFor(LevelId('a')), 1);
      expect(
        () => progress.starsByLevel[LevelId('a')] = 3,
        throwsUnsupportedError,
      );
    });
  });
}
