import 'dart:math';

import 'package:adapters/presenters/cell_view.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:test/test.dart';

void main() {
  group('CellView', () {
    final square = CellView(const HexCoord(0, 0), const [
      Point(0, 0),
      Point(2, 0),
      Point(2, 2),
      Point(0, 2),
    ]);

    test('should_contain_a_point_when_it_lies_inside_the_cell', () {
      // Arrange
      const inside = Point<double>(1, 1);

      // Act
      final contains = square.contains(inside);

      // Assert
      expect(contains, isTrue);
    });

    test('should_not_contain_a_point_when_it_lies_outside_the_cell', () {
      // Arrange
      const outside = Point<double>(3, 1);

      // Act
      final contains = square.contains(outside);

      // Assert
      expect(contains, isFalse);
    });

    test('should_give_the_middle_of_its_corners_when_asked_for_its_center', () {
      // Arrange
      // Act
      final center = square.center;

      // Assert
      expect(center, const Point<double>(1, 1));
    });
  });
}
