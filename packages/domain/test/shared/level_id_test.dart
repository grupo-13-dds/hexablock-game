import 'package:domain/shared/game_result.dart';
import 'package:domain/shared/level_id.dart';
import 'package:test/test.dart';

void main() {
  group('LevelId', () {
    test('should_be_equal_when_the_values_match', () {
      // Rule: PAT-09.
      // Arrange
      final a = LevelId(['l', '1'].join());
      final b = LevelId('l1');

      // Act
      final same = a == b;

      // Assert
      expect(same, isTrue);
      expect(a.hashCode, b.hashCode);
    });

    test('should_differ_from_every_level_when_it_is_none', () {
      // Rule: PAT-09.
      // Arrange
      final level = LevelId('l1');

      // Act
      final same = LevelId.none == level;

      // Assert
      expect(same, isFalse);
    });

    test('should_refuse_a_value_of_only_spaces_when_created', () {
      // Rule: PAT-09.
      // Arrange
      const blank = '   ';

      // Act
      LevelId create() => LevelId(blank);

      // Assert
      expect(create, throwsArgumentError);
    });

    test('should_refuse_an_empty_value_when_created', () {
      // Rule: PAT-09.
      // Arrange
      final empty = ['', ''].join();

      // Act
      LevelId create() => LevelId(empty);

      // Assert
      expect(create, throwsArgumentError);
    });
  });

  group('GameResult', () {
    test('should_belong_to_no_level_when_none_is_given', () {
      // Rule: PAT-09.
      // Arrange / Act
      const result = GameResult(25, false, Duration(seconds: 30));

      // Assert
      expect(result.levelId, LevelId.none);
    });
  });
}
