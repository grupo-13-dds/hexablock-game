import 'package:domain/engine/seeded_random.dart';
import 'package:test/test.dart';

void main() {
  group('SeededRandom', () {
    test('should_match_the_reference_mulberry32_values_when_seed_is_1', () {
      // Arrange
      final random = SeededRandom(1);

      // Act
      final values = [
        random.nextUint32(),
        random.nextUint32(),
        random.nextUint32(),
      ];

      // Assert
      expect(values, [2693262067, 11749833, 2265367787]);
    });

    test('should_match_the_reference_mulberry32_values_when_seed_is_12345', () {
      // Arrange
      final random = SeededRandom(12345);

      // Act
      final values = [random.nextUint32(), random.nextUint32()];

      // Assert
      expect(values, [4207900869, 1317490944]);
    });

    test('should_repeat_the_sequence_when_the_seed_is_the_same', () {
      // Arrange
      final a = SeededRandom(42);
      final b = SeededRandom(42);

      // Act
      final fromA = [for (var i = 0; i < 20; i++) a.nextInt(100)];
      final fromB = [for (var i = 0; i < 20; i++) b.nextInt(100)];

      // Assert
      expect(fromA, fromB);
    });

    test('should_differ_when_the_seeds_differ', () {
      // Arrange
      final a = SeededRandom(1);
      final b = SeededRandom(2);

      // Act
      final fromA = [for (var i = 0; i < 10; i++) a.nextInt(1000)];
      final fromB = [for (var i = 0; i < 10; i++) b.nextInt(1000)];

      // Assert
      expect(fromA, isNot(fromB));
    });

    test('should_stay_in_range_when_asking_below_max', () {
      // Arrange
      final random = SeededRandom(7);

      // Act
      final values = [for (var i = 0; i < 200; i++) random.nextInt(6)];

      // Assert
      expect(values.every((v) => v >= 0 && v < 6), isTrue);
      expect(values.toSet(), hasLength(6));
    });

    test('should_continue_from_the_same_point_when_cloned', () {
      // Arrange
      final random = SeededRandom(99)
        ..nextInt(10)
        ..nextInt(10);
      final copy = random.clone();

      // Act
      final fromOriginal = [for (var i = 0; i < 5; i++) random.nextInt(50)];
      final fromCopy = [for (var i = 0; i < 5; i++) copy.nextInt(50)];

      // Assert
      expect(fromCopy, fromOriginal);
    });

    test('should_not_move_the_original_when_the_clone_advances', () {
      // Arrange
      final random = SeededRandom(5);
      final reference = SeededRandom(5);
      final copy = random.clone();

      // Act
      copy.nextInt(10);

      // Assert
      expect(random.nextInt(1000), reference.nextInt(1000));
    });

    test('should_report_the_seed_when_asked', () {
      // Arrange
      final random = SeededRandom(321)..nextInt(5);

      // Act
      final seed = random.seed;

      // Assert
      expect(seed, 321);
    });

    test('should_reject_a_non_positive_max_when_asking_a_number', () {
      // Arrange
      final random = SeededRandom(1);

      // Act / Assert
      expect(() => random.nextInt(0), throwsArgumentError);
    });

    test('should_repeat_the_next_draws_when_a_copy_made_earlier_draws', () {
      // Rule: MRG-10.
      // Arrange: the copy is what a snapshot of a state keeps.
      final random = SeededRandom(7);
      random.nextInt(100);
      final saved = random.clone();
      final drawn = [random.nextInt(100), random.nextInt(100)];

      // Act
      final again = [saved.nextInt(100), saved.nextInt(100)];

      // Assert
      expect(again, drawn);
    });

    test('should_keep_its_seed_when_cloned', () {
      // Rule: MRG-11.
      // Arrange
      final random = SeededRandom(7)..nextInt(100);

      // Act
      final copy = random.clone();

      // Assert
      expect(copy.seed, 7);
    });

    test('should_count_each_draw_when_numbers_are_drawn', () {
      // Arrange
      final random = SeededRandom(42);

      // Act
      random
        ..nextInt(6)
        ..nextInt(6)
        ..nextUint32();

      // Assert
      expect(random.step, 3);
    });

    test('should_continue_the_same_sequence_when_rebuilt_at_its_step', () {
      // Rule: LIN-11, MRG-11.
      // Arrange
      final original = SeededRandom(42)
        ..nextInt(9)
        ..nextInt(9);
      final rebuilt = SeededRandom(1).at(seed: 42, step: original.step);

      // Act
      final next = [for (var i = 0; i < 5; i++) rebuilt.nextInt(1000)];

      // Assert
      expect(next, [for (var i = 0; i < 5; i++) original.nextInt(1000)]);
    });

    test('should_keep_the_seed_and_step_when_rebuilt', () {
      // Arrange
      final random = SeededRandom(1);

      // Act
      final rebuilt = random.at(seed: 42, step: 7);

      // Assert
      expect([rebuilt.seed, rebuilt.step], [42, 7]);
    });

    test('should_keep_the_step_when_cloned', () {
      // Arrange
      final random = SeededRandom(42)..nextInt(4);

      // Act
      final copy = random.clone();

      // Assert
      expect(copy.step, 1);
    });

    test('should_throw_an_argument_error_when_rebuilt_at_a_negative_step', () {
      // Arrange
      final random = SeededRandom(42);

      // Act
      void rebuild() => random.at(seed: 42, step: -1);

      // Assert
      expect(rebuild, throwsArgumentError);
    });
  });
}
