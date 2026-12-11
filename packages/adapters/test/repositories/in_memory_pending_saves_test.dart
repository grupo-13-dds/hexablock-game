import 'package:adapters/repositories/in_memory_pending_saves.dart';
import 'package:domain/engine/game_result.dart';
import 'package:test/test.dart';

const _first = GameResult(100, true, Duration(seconds: 1));
const _second = GameResult(200, true, Duration(seconds: 2));

void main() {
  group('InMemoryPendingSaves', () {
    test('should_count_one_more_failure_when_a_retry_of_it_fails', () async {
      // Rule: APP-09.
      // Arrange
      final saves = InMemoryPendingSaves();
      await saves.add(_first);
      final pending = (await saves.all()).single;

      // Act
      await saves.failed(pending);

      // Assert
      final counted = (await saves.all()).single;
      expect([counted.result, counted.failures], [same(_first), 1]);
    });

    test('should_keep_the_others_when_one_is_saved', () async {
      // Rule: APP-09.
      // Arrange
      final saves = InMemoryPendingSaves();
      await saves.add(_first);
      await saves.add(_second);
      final saved = (await saves.all()).first;

      // Act
      await saves.saved(saved);

      // Assert
      final left = await saves.all();
      expect([for (final save in left) save.result], [same(_second)]);
    });
  });
}
