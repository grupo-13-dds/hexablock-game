import 'package:domain/geometry/composite_shape.dart';
import 'package:domain/geometry/hex_cell.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/shape_outlines.dart';
import 'package:test/test.dart';

void main() {
  group('ShapeOutlines', () {
    test('should_have_61_cells_when_hexagon_has_radius_4', () {
      // Arrange
      const radius = 4;

      // Act
      final shape = ShapeOutlines.hexagon(radius);

      // Assert
      expect(shape.size, 61);
    });

    test('should_be_a_single_cell_when_hexagon_has_radius_0', () {
      // Arrange
      const radius = 0;

      // Act
      final shape = ShapeOutlines.hexagon(radius);

      // Assert
      expect(shape.cells, {HexCoord.origin});
    });

    test('should_have_width_times_height_cells_when_parallelogram', () {
      // Arrange
      const width = 3;
      const height = 5;

      // Act
      final shape = ShapeOutlines.parallelogram(width, height);

      // Assert
      expect(shape.size, 15);
    });

    test('should_have_triangular_number_of_cells_when_triangle', () {
      // Arrange
      const size = 4;

      // Act
      final shape = ShapeOutlines.triangle(size);

      // Assert
      expect(shape.size, 10);
    });

    test('should_reject_non_positive_sizes_when_outline_is_requested', () {
      // Arrange / Act / Assert
      expect(() => ShapeOutlines.hexagon(-1), throwsArgumentError);
      expect(() => ShapeOutlines.parallelogram(0, 2), throwsArgumentError);
      expect(() => ShapeOutlines.parallelogram(2, 0), throwsArgumentError);
      expect(() => ShapeOutlines.triangle(0), throwsArgumentError);
    });
  });

  group('CompositeShape', () {
    test('should_return_identical_cells_when_rotated_six_steps', () {
      // Arrange
      final shape = ShapeOutlines.triangle(3);

      // Act
      final rotated = shape.rotated(6);

      // Assert
      expect(rotated.cells, shape.cells);
    });

    test('should_turn_every_cell_when_rotated_one_step', () {
      // Arrange
      final shape = ShapeOutlines.parallelogram(3, 1);

      // Act
      final rotated = shape.rotated(1);

      // Assert
      expect(rotated.cells, {
        const HexCoord(0, 0),
        const HexCoord(1, -1),
        const HexCoord(2, -2),
      });
    });

    test('should_move_every_cell_when_translated', () {
      // Arrange
      final shape = ShapeOutlines.parallelogram(2, 1);

      // Act
      final moved = shape.translated(const HexCoord(5, 5));

      // Assert
      expect(moved.cells, {const HexCoord(5, 5), const HexCoord(6, 5)});
    });

    test('should_merge_children_cells_when_children_overlap', () {
      // Arrange
      final shape = CompositeShape([
        const HexCell(HexCoord(0, 0)),
        CompositeShape([
          const HexCell(HexCoord(0, 0)),
          const HexCell(HexCoord(1, 0)),
        ]),
      ]);

      // Act
      final size = shape.size;

      // Assert
      expect(size, 2);
      expect(shape.contains(const HexCoord(1, 0)), isTrue);
      expect(shape.contains(const HexCoord(2, 0)), isFalse);
    });
  });

  group('HexCell', () {
    test('should_rotate_its_coordinate_when_rotated', () {
      // Arrange
      const cell = HexCell(HexCoord(1, 0));

      // Act
      final rotated = cell.rotated(1);

      // Assert
      expect(rotated.cells, {const HexCoord(1, -1)});
    });
  });
}
