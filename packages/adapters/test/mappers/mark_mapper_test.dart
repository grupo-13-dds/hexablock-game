import 'package:adapters/mappers/high_score_mark_mapper.dart';
import 'package:adapters/mappers/level_stars_mark_mapper.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:test/test.dart';

void main() {
  group('HighScoreMarkMapper', () {
    test('should_send_only_the_score_when_writing_a_high_score', () {
      // Rule: LIN-12, MRG-12.
      // Arrange
      const best = GameResult(900, true, Duration(minutes: 3));

      // Act
      final mark = const HighScoreMarkMapper().toMark(best);

      // Assert
      expect(mark, {
        'metrics': {'score': 900},
      });
    });

    test('should_refuse_a_mark_when_it_has_no_score', () {
      // Act and Assert
      expect(
        () =>
            const HighScoreMarkMapper().fromMetrics(LevelId.none, {'stars': 3}),
        throwsFormatException,
      );
    });
  });

  group('LevelStarsMarkMapper', () {
    test('should_send_the_level_stars_and_time_when_writing_a_level_best', () {
      // Rule: FIT-14.
      // Arrange
      final best = GameResult(
        2,
        true,
        const Duration(milliseconds: 41200),
        levelId: LevelId('fit-01'),
      );

      // Act
      final mark = const LevelStarsMarkMapper().toMark(best);

      // Assert
      expect(mark, {
        'levelId': 'fit-01',
        'metrics': {'stars': 2, 'elapsedMs': 41200},
      });
    });

    test('should_read_back_the_same_play_when_a_mark_is_written_and_read', () {
      // Rule: FIT-14.
      // Arrange
      const mapper = LevelStarsMarkMapper();
      final best = GameResult(
        3,
        true,
        const Duration(seconds: 20),
        levelId: LevelId('fit-02'),
      );

      // Act
      final read = mapper.fromMetrics(
        best.levelId,
        mapper.toMark(best)['metrics'],
      );

      // Assert
      expect(read.score, 3);
      expect(read.elapsed, const Duration(seconds: 20));
      expect(read.levelId, LevelId('fit-02'));
    });
  });
}
