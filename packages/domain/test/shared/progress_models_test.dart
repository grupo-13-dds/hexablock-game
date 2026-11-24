import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/high_score_progress.dart';
import 'package:domain/shared/level_stars_progress.dart';
import 'package:domain/shared/progress.dart';
import 'package:test/test.dart';

/// A play of the level [level] that earned [stars] in [seconds].
GameResult _fitWin(String level, int stars, int seconds) => GameResult(
  stars,
  true,
  Duration(seconds: seconds),
  levelId: LevelId(level),
);

/// A finished Lines or Merge game that scored [score].
GameResult _endless(int score) =>
    GameResult(score, false, const Duration(minutes: 3));

void main() {
  group('HighScoreProgress', () {
    test('should_beat_the_best_when_the_score_is_higher', () {
      // Rule: LIN-12, MRG-12.
      // Arrange
      const model = HighScoreProgress();

      // Act
      final beats = model.beats(_endless(25), _endless(10));

      // Assert
      expect(beats, isTrue);
    });

    test('should_not_beat_the_best_when_the_score_is_not_higher', () {
      // Rule: LIN-12, MRG-12.
      // Arrange
      const model = HighScoreProgress();

      // Act
      final equal = model.beats(_endless(25), _endless(25));
      final lower = model.beats(_endless(10), _endless(25));

      // Assert
      expect(equal, isFalse);
      expect(lower, isFalse);
    });
  });

  group('LevelStarsProgress', () {
    test('should_beat_the_best_when_it_has_more_stars', () {
      // Rule: FIT-14.
      // Arrange: more stars wins, even when slower.
      const model = LevelStarsProgress();

      // Act
      final beats = model.beats(_fitWin('l1', 3, 90), _fitWin('l1', 2, 20));

      // Assert
      expect(beats, isTrue);
    });

    test('should_beat_the_best_when_it_has_the_same_stars_in_less_time', () {
      // Rule: FIT-14.
      // Arrange
      const model = LevelStarsProgress();

      // Act
      final beats = model.beats(_fitWin('l1', 2, 30), _fitWin('l1', 2, 45));

      // Assert
      expect(beats, isTrue);
    });

    test('should_not_beat_the_best_when_it_has_the_same_stars_and_time', () {
      // Rule: FIT-14.
      // Arrange
      const model = LevelStarsProgress();

      // Act
      final slower = model.beats(_fitWin('l1', 2, 50), _fitWin('l1', 2, 45));
      final same = model.beats(_fitWin('l1', 2, 45), _fitWin('l1', 2, 45));

      // Assert
      expect(slower, isFalse);
      expect(same, isFalse);
    });

    test('should_not_beat_the_best_when_it_has_fewer_stars_even_if_faster', () {
      // Rule: FIT-14.
      // Arrange
      const model = LevelStarsProgress();

      // Act
      final beats = model.beats(_fitWin('l1', 1, 5), _fitWin('l1', 3, 60));

      // Assert
      expect(beats, isFalse);
    });
  });

  group('Progress', () {
    test('should_record_the_game_as_the_high_score_when_it_beats_it', () {
      // Rule: LIN-12.
      // Arrange
      final saved = Progress().record(_endless(10), const HighScoreProgress());

      // Act
      final next = saved.record(_endless(25), const HighScoreProgress());

      // Assert: the best play is kept under no level, with its time.
      expect(next.scoreFor(LevelId.none), 25);
      expect(next.bests[LevelId.none]?.elapsed, const Duration(minutes: 3));
    });

    test('should_keep_the_high_score_when_the_game_scores_less', () {
      // Rule: LIN-12, MRG-12.
      // Arrange
      final saved = Progress().record(_endless(40), const HighScoreProgress());

      // Act
      final next = saved.record(_endless(25), const HighScoreProgress());

      // Assert
      expect(next, same(saved));
      expect(next.scoreFor(LevelId.none), 40);
    });

    test('should_record_the_stars_and_the_time_when_a_level_is_won', () {
      // Rule: FIT-14.
      // Arrange
      final saved = Progress();

      // Act
      final next = saved.record(
        _fitWin('l1', 3, 42),
        const LevelStarsProgress(),
      );

      // Assert
      expect(next.scoreFor(LevelId('l1')), 3);
      expect(next.bests[LevelId('l1')]?.elapsed, const Duration(seconds: 42));
    });

    test('should_replace_the_record_when_the_same_stars_are_faster', () {
      // Rule: FIT-14.
      // Arrange
      final saved = Progress().record(
        _fitWin('l1', 2, 45),
        const LevelStarsProgress(),
      );

      // Act
      final next = saved.record(
        _fitWin('l1', 2, 30),
        const LevelStarsProgress(),
      );

      // Assert
      expect(next.scoreFor(LevelId('l1')), 2);
      expect(next.bests[LevelId('l1')]?.elapsed, const Duration(seconds: 30));
    });

    test('should_keep_the_other_levels_when_a_level_is_recorded', () {
      // Rule: FIT-14.
      // Arrange
      final saved = Progress().record(
        _fitWin('l1', 3, 20),
        const LevelStarsProgress(),
      );

      // Act
      final next = saved.record(
        _fitWin('l2', 1, 70),
        const LevelStarsProgress(),
      );

      // Assert
      expect(next.scoreFor(LevelId('l1')), 3);
      expect(next.scoreFor(LevelId('l2')), 1);
    });

    test('should_change_nothing_when_the_result_has_no_stars', () {
      // Rule: FIT-14.
      // Arrange: only a won level records; a play that is not won scores 0.
      final saved = Progress();
      final notWon = GameResult(
        0,
        false,
        const Duration(seconds: 9),
        levelId: LevelId('l1'),
      );

      // Act
      final next = saved.record(notWon, const LevelStarsProgress());

      // Assert
      expect(next, same(saved));
      expect(next.bests, isEmpty);
    });

    test('should_give_zero_when_a_stage_was_never_played', () {
      // Rule: APP-09.
      // Arrange
      final progress = Progress();

      // Act
      final score = progress.scoreFor(LevelId('x'));

      // Assert
      expect(score, 0);
    });

    test('should_not_change_the_original_when_a_result_is_recorded', () {
      // Rule: APP-09.
      // Arrange
      final progress = Progress();

      // Act
      final updated = progress.record(_endless(5), const HighScoreProgress());

      // Assert
      expect(progress.scoreFor(LevelId.none), 0);
      expect(updated.scoreFor(LevelId.none), 5);
    });

    test('should_expose_an_unmodifiable_map_when_the_bests_are_read', () {
      // Rule: APP-09.
      // Arrange
      final source = {LevelId('a'): _fitWin('a', 1, 10)};
      final progress = Progress(bests: source);

      // Act
      source[LevelId('a')] = _fitWin('a', 3, 10);

      // Assert
      expect(progress.scoreFor(LevelId('a')), 1);
      expect(
        () => progress.bests[LevelId('a')] = _fitWin('a', 3, 10),
        throwsUnsupportedError,
      );
    });
  });
}
