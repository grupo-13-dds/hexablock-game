import 'package:adapters/mappers/progress_json_mapper.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/progress.dart';
import 'package:test/test.dart';

void main() {
  group('ProgressJsonMapper', () {
    const mapper = ProgressJsonMapper();

    test('should_give_back_every_best_when_progress_is_written_and_read', () {
      // Arrange
      final progress = Progress(
        bests: {
          LevelId('fit-01'): GameResult(
            2,
            true,
            const Duration(milliseconds: 41200),
            levelId: LevelId('fit-01'),
          ),
          LevelId.none: const GameResult(1200, false, Duration(seconds: 95)),
        },
      );

      // Act
      final read = mapper.fromJson(mapper.toJson(progress));

      // Assert
      expect(_describe(read), {'fit-01: 2 won 41200ms', ': 1200 lost 95000ms'});
    });

    test('should_give_back_empty_progress_when_nothing_was_played', () {
      // Arrange
      final progress = Progress();

      // Act
      final read = mapper.fromJson(mapper.toJson(progress));

      // Assert
      expect(read.bests, isEmpty);
    });

    test('should_throw_format_exception_when_text_is_not_json', () {
      // Arrange
      const text = 'not json';

      // Act
      Progress act() => mapper.fromJson(text);

      // Assert
      expect(act, throwsFormatException);
    });

    test('should_throw_format_exception_when_a_best_misses_a_field', () {
      // Arrange
      const text = '{"bests": [{"levelId": "fit-01", "score": 2}]}';

      // Act
      Progress act() => mapper.fromJson(text);

      // Assert
      expect(act, throwsFormatException);
    });
  });
}

Set<String> _describe(Progress progress) => {
  for (final best in progress.bests.values)
    '${best.levelId.value}: ${best.score} ${best.won ? 'won' : 'lost'} '
        '${best.elapsed.inMilliseconds}ms',
};
