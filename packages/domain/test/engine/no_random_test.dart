import 'package:domain/engine/no_random.dart';
import 'package:test/test.dart';

void main() {
  group('NoRandom', () {
    test('should_always_give_zero_when_asked_for_a_number', () {
      // Arrange
      const random = NoRandom();

      // Act
      final drawn = [random.nextInt(10), random.nextInt(3), random.nextInt(1)];

      // Assert
      expect(drawn, [0, 0, 0]);
    });

    test('should_reject_a_non_positive_max_when_asked_for_a_number', () {
      // Arrange
      const random = NoRandom();

      // Act
      void ask() => random.nextInt(0);

      // Assert
      expect(ask, throwsArgumentError);
    });

    test('should_be_its_own_copy_when_cloned', () {
      // Arrange: it has no position to copy.
      const random = NoRandom();

      // Act
      final copy = random.clone();

      // Assert
      expect(copy, same(random));
    });

    test('should_report_seed_zero_when_asked_for_its_seed', () {
      // Arrange
      const random = NoRandom();

      // Act
      final seed = random.seed;

      // Assert
      expect(seed, 0);
    });
  });
}
