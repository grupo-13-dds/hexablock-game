import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/board/hexagon_board_builder.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:test/test.dart';

import '../support/tag_cell.dart';

void main() {
  group('HexagonBoardBuilder', () {
    test('should_build_61_cells_when_the_radius_is_4', () {
      // Arrange
      final builder = HexagonBoardBuilder<FakeTagCell>(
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
      final builder = HexagonBoardBuilder<FakeTagCell>(
        const HexGeometry(),
        radius: 2,
      );

      // Act
      final board = builder.build();

      // Assert
      expect(board.outline.size, 19);
    });

    test('should_reject_the_radius_when_it_is_below_1', () {
      // Arrange / Act / Assert
      expect(
        () => HexagonBoardBuilder<FakeTagCell>(const HexGeometry(), radius: 0),
        throwsArgumentError,
      );
      expect(
        () => HexagonBoardBuilder<FakeTagCell>(const HexGeometry(), radius: -1),
        throwsArgumentError,
      );
    });

    test('should_put_the_cell_at_the_coordinate_when_place_is_called', () {
      // Arrange
      final builder = HexagonBoardBuilder<FakeTagCell>(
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
      final builder = HexagonBoardBuilder<FakeTagCell>(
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
}
