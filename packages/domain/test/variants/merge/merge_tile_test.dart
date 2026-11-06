import 'package:domain/variants/merge/merge_tile.dart';
import 'package:test/test.dart';

void main() {
  group('MergeTile', () {
    test('should_merge_when_the_values_are_equal', () {
      // Rule: MRG-02.
      // Arrange
      final tile = MergeTile(4);

      // Act
      final canMerge = tile.canMergeWith(MergeTile(4));

      // Assert
      expect(canMerge, isTrue);
    });

    test('should_not_merge_when_the_values_differ', () {
      // Rule: MRG-02.
      // Arrange
      final tile = MergeTile(4);

      // Act
      final canMerge = tile.canMergeWith(MergeTile(8));

      // Assert
      expect(canMerge, isFalse);
    });

    test('should_double_the_value_when_merged', () {
      // Rule: MRG-02.
      // Arrange
      final tile = MergeTile(8);

      // Act
      final merged = tile.mergeWith(MergeTile(8));

      // Assert
      expect(merged.value, 16);
    });

    test('should_be_equal_when_the_values_are_equal', () {
      // Arrange
      final first = MergeTile(2);
      final second = MergeTile(2);

      // Act
      final equal = first == second && first.hashCode == second.hashCode;

      // Assert
      expect(equal, isTrue);
    });

    test('should_be_different_when_the_values_differ', () {
      // Arrange
      final first = MergeTile(2);
      final second = MergeTile(4);

      // Act
      final equal = first == second;

      // Assert
      expect(equal, isFalse);
    });

    test('should_reject_the_value_when_it_is_not_a_power_of_two', () {
      // Rule: MRG-02.
      // Arrange
      const value = 6;

      // Act
      MergeTile build() => MergeTile(value);

      // Assert
      expect(build, throwsA(isA<ArgumentError>()));
    });

    test('should_reject_the_value_when_it_is_below_two', () {
      // Rule: MRG-02.
      // Arrange
      const value = 1;

      // Act
      MergeTile build() => MergeTile(value);

      // Assert
      expect(build, throwsArgumentError);
    });

    test('should_throw_when_merging_with_a_different_value', () {
      // Rule: MRG-02.
      // Arrange
      final tile = MergeTile(4);

      // Act
      MergeTile merge() => tile.mergeWith(MergeTile(8));

      // Assert
      expect(merge, throwsArgumentError);
    });

    test('should_return_an_equal_new_tile_when_cloned', () {
      // Arrange
      final tile = MergeTile(8);

      // Act
      final copy = tile.clone();

      // Assert
      expect(copy, tile);
      expect(identical(copy, tile), isFalse);
    });
  });
}
