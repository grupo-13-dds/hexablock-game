import 'package:domain/variants/merge/merge_tile.dart';
import 'package:test/test.dart';

void main() {
  group('MergeTile', () {
    test('should_merge_when_the_values_are_equal', () {
      // Arrange
      const tile = MergeTile(4);

      // Act
      final canMerge = tile.canMergeWith(const MergeTile(4));

      // Assert
      expect(canMerge, isTrue);
    });

    test('should_not_merge_when_the_values_differ', () {
      // Arrange
      const tile = MergeTile(4);

      // Act
      final canMerge = tile.canMergeWith(const MergeTile(8));

      // Assert
      expect(canMerge, isFalse);
    });

    test('should_double_the_value_when_merged', () {
      // Arrange
      const tile = MergeTile(8);

      // Act
      final merged = tile.mergeWith(const MergeTile(8));

      // Assert
      expect(merged.value, 16);
    });

    test('should_be_equal_when_the_values_are_equal', () {
      // Arrange
      const first = MergeTile(2);
      const second = MergeTile(2);

      // Act
      final equal = first == second && first.hashCode == second.hashCode;

      // Assert
      expect(equal, isTrue);
    });

    test('should_be_different_when_the_values_differ', () {
      // Arrange
      const first = MergeTile(2);
      const second = MergeTile(4);

      // Act
      final equal = first == second;

      // Assert
      expect(equal, isFalse);
    });

    test('should_reject_the_value_when_it_is_not_a_power_of_two', () {
      // Arrange
      const value = 6;

      // Act
      MergeTile build() => MergeTile(value);

      // Assert
      expect(build, throwsA(isA<AssertionError>()));
    });
  });
}
