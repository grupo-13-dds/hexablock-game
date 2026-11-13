import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/board/radial_board_builder.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:test/test.dart';

import '../geometry/fake_square_grid.dart';
import '../support/tag_cell.dart';

void main() {
  group('RadialBoardBuilder', () {
    test('should_build_61_cells_when_the_radius_is_4', () {
      // Arrange
      final builder = RadialBoardBuilder<FakeTagCell>(
        const HexGeometry(),
        radius: 4,
      );

      // Act
      final board = builder.build();

      // Assert
      expect(board.outline.size, 61);
      expect(board.cellCount, 0);
    });

    test('should_build_19_cells_when_the_radius_is_2', () {
      // Arrange
      final builder = RadialBoardBuilder<FakeTagCell>(
        const HexGeometry(),
        radius: 2,
      );

      // Act
      final board = builder.build();

      // Assert
      expect(board.outline.size, 19);
    });

    test('should_list_the_cells_ring_by_ring_in_walking_order_when_built', () {
      // Rule: GEN-01.
      // Arrange
      const geometry = HexGeometry();
      final builder = RadialBoardBuilder<FakeTagCell>(geometry, radius: 2);
      final walked = [
        for (var distance = 0; distance <= 2; distance++)
          ...geometry.ring(geometry.origin, distance),
      ];

      // Act
      final board = builder.build();

      // Assert
      expect(board.outline.cells.toList(), walked);
      expect(board.emptyCoords, walked);
    });

    test('should_reject_the_radius_when_it_is_below_1', () {
      // Arrange / Act / Assert
      expect(
        () => RadialBoardBuilder<FakeTagCell>(const HexGeometry(), radius: 0),
        throwsArgumentError,
      );
      expect(
        () => RadialBoardBuilder<FakeTagCell>(const HexGeometry(), radius: -1),
        throwsArgumentError,
      );
    });

    test('should_put_the_cell_at_the_coordinate_when_place_is_called', () {
      // Arrange
      final builder = RadialBoardBuilder<FakeTagCell>(
        const HexGeometry(),
        radius: 1,
      );

      // Act
      final board = builder
          .place(const HexCoord(1, 0), const FakeTagCell('a'))
          .build();

      // Assert
      expect(board.at(const HexCoord(1, 0)), const FakeTagCell('a'));
    });

    test('should_throw_when_the_placed_cell_is_outside_the_hexagon', () {
      // Arrange
      final builder = RadialBoardBuilder<FakeTagCell>(
        const HexGeometry(),
        radius: 1,
      );

      // Act / Assert
      expect(
        () => builder.place(const HexCoord(5, 5), const FakeTagCell('a')),
        throwsArgumentError,
      );
    });
  });

  group('RadialBoardBuilder on a square grid', () {
    test('should_build_a_square_when_the_grid_is_square', () {
      // Arrange
      final builder = RadialBoardBuilder<FakeTagCell>(
        const FakeSquareGeometry(),
        radius: 2,
      );

      // Act
      final board = builder.build();

      // Assert: the rings at 0, 1 and 2 steps make a 5 by 5 square.
      expect(board.outline.size, 25);
      expect(board.contains(const FakeSquareCoord(2, -2)), isTrue);
      expect(board.contains(const FakeSquareCoord(3, 0)), isFalse);
    });
  });
}
