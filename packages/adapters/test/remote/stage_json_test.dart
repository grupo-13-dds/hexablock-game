import 'package:adapters/remote/stage_json.dart';
import 'package:domain/engine/level_id.dart';
import 'package:test/test.dart';

void main() {
  group('stageFrom', () {
    test('should_read_the_level_without_its_spaces_when_the_id_has_them', () {
      // Rule: FIT-17.
      // Arrange
      const answer = ' fit-01 ';

      // Act
      final stage = stageFrom(answer);

      // Assert
      expect(stage, LevelId('fit-01'));
    });
  });
}
