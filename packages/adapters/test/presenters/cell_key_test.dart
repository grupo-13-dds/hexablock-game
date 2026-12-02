import 'package:adapters/presenters/cell_key.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:test/test.dart';

void main() {
  group('CellKey', () {
    test('should_be_equal_when_the_coordinates_are_equal', () {
      // Rule: PAT-10.
      // Arrange
      const first = CellKey(HexCoord(1, -2));
      const second = CellKey(HexCoord(1, -2));

      // Act
      final same = {first: 'cell'}[second];

      // Assert
      expect(first, second);
      expect(same, 'cell');
    });

    test('should_differ_when_the_coordinates_differ', () {
      // Rule: PAT-10.
      // Arrange
      const first = CellKey(HexCoord(1, -2));

      // Act
      const other = CellKey(HexCoord(-2, 1));

      // Assert
      expect(first, isNot(other));
    });
  });
}
