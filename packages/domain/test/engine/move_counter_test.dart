import 'package:domain/engine/move_counter.dart';
import 'package:test/test.dart';

void main() {
  group('MoveCounter', () {
    test('should_start_at_zero_when_created', () {
      // Arrange / Act
      final counter = MoveCounter();

      // Assert
      expect(counter.moves, 0);
    });

    test('should_count_on_from_the_given_moves_when_created_with_them', () {
      // Arrange
      final counter = MoveCounter(moves: 12);

      // Act
      counter.increment();

      // Assert
      expect(counter.moves, 13);
    });

    test('should_throw_an_argument_error_when_created_with_negative_moves', () {
      // Arrange / Act
      void create() => MoveCounter(moves: -1);

      // Assert
      expect(create, throwsArgumentError);
    });
  });
}
