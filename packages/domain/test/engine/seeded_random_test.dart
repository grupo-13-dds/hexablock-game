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

    test(
      'should_repeat_the_next_draws_when_moved_back_to_a_saved_position',
      () {
        // Rule: MRG-10.
        // Arrange
        final random = SeededRandom(7);
        random.nextInt(100);
        final saved = random.position;
        final drawn = [random.nextInt(100), random.nextInt(100)];

        // Act
        random.moveTo(saved);

        // Assert
        expect([random.nextInt(100), random.nextInt(100)], drawn);
      },
    );

    test('should_change_its_position_when_it_draws', () {
      // Rule: MRG-11.
      // Arrange
      final random = SeededRandom(7);
      final before = random.position;

      // Act
      random.nextInt(100);

      // Assert
      expect(random.position, isNot(before));
    });

    test('should_accept_the_first_and_last_32_bit_positions_when_moving', () {
      // Rule: MRG-11.
      // Arrange
      final random = SeededRandom(7);

      // Act
      random.moveTo(0);
      final atFirst = random.position;
      random.moveTo(0xFFFFFFFF);
      final atLast = random.position;

      // Assert
      expect(atFirst, 0);
      expect(atLast, 0xFFFFFFFF);
    });

    test('should_refuse_a_position_outside_32_bits_when_moving', () {
      // Rule: MRG-11.
      // Arrange
      final random = SeededRandom(7);

      // Act
      void below() => random.moveTo(-1);
      void above() => random.moveTo(0x100000000);

      // Assert
      expect(below, throwsArgumentError);
      expect(above, throwsArgumentError);
    });
  });
}
