import 'package:domain/shared/seeded_random.dart';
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

    test('should_repeat_the_next_draws_when_restored_from_a_saved_copy', () {
      // Rule: MRG-10.
      // Arrange
      final random = SeededRandom(7);
      random.nextInt(100);
      final saved = random.clone();
      final drawn = [random.nextInt(100), random.nextInt(100)];

      // Act
      random.restoreFrom(saved);

      // Assert
      expect([random.nextInt(100), random.nextInt(100)], drawn);
    });

    test(
      'should_keep_the_saved_copy_unchanged_when_the_restored_one_draws',
      () {
        // Rule: MRG-10.
        // Arrange
        final random = SeededRandom(7);
        final saved = random.clone();
        final expected = saved.clone().nextInt(100);
        random.restoreFrom(saved);

        // Act
        random.nextInt(100);

        // Assert
        expect(saved.nextInt(100), expected);
      },
    );

    test('should_reject_a_copy_of_another_seed_when_restoring', () {
      // Rule: MRG-11.
      // Arrange
      final random = SeededRandom(7);
      final other = SeededRandom(8);

      // Act
      void restore() => random.restoreFrom(other);

      // Assert
      expect(restore, throwsArgumentError);
    });
  });
}
