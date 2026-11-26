import 'package:adapters/repositories/in_memory_active_match.dart';
import 'package:test/test.dart';

void main() {
  group('InMemoryActiveMatch', () {
    test('should_give_back_the_held_match_when_one_was_held', () {
      // Rule: ARC-03.
      // Arrange
      final match = InMemoryActiveMatch<String>();
      match.hold('first match');

      // Act
      final current = match.current;

      // Assert
      expect(current, 'first match');
    });

    test('should_give_back_the_latest_match_when_a_second_one_is_held', () {
      // Rule: ARC-03.
      // Arrange
      final match = InMemoryActiveMatch<String>();
      match.hold('first match');
      match.hold('second match');

      // Act
      final current = match.current;

      // Assert: the later match replaces the earlier one.
      expect(current, 'second match');
    });

    test('should_throw_a_state_error_when_no_match_was_held', () {
      // Rule: ARC-03.
      // Arrange
      final match = InMemoryActiveMatch<String>();

      // Act
      String read() => match.current;

      // Assert
      expect(read, throwsStateError);
    });
  });
}
