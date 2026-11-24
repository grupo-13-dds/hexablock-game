import 'dart:math';

import 'package:adapters/presenters/hex_board_layout.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:test/test.dart';

void main() {
  group('HexBoardLayout', () {
    const layout = HexBoardLayout();

    test('should_give_six_corners_when_a_cell_is_drawn', () {
      // Arrange
      const cell = HexCoord(0, 0);

      // Act
      final corners = layout.cornersOf(cell);

      // Assert
      expect(corners, hasLength(6));
    });

    test('should_draw_the_east_neighbor_to_the_right_when_cells_are_drawn', () {
      // Arrange
      const cell = HexCoord(0, 0);
      const east = HexCoord(1, 0);

      // Act
      final right = _center(layout.cornersOf(east));

      // Assert
      expect(right.x, greaterThan(_center(layout.cornersOf(cell)).x));
    });

    test('should_share_an_edge_when_two_neighbors_are_drawn', () {
      // Arrange
      const cell = HexCoord(0, 0);
      const southEast = HexCoord(0, 1);

      // Act
      final shared = _rounded(
        layout.cornersOf(cell),
      ).intersection(_rounded(layout.cornersOf(southEast)));

      // Assert
      expect(shared, hasLength(2));
    });
  });
}

Point<double> _center(List<Point<double>> corners) => Point(
  corners.map((c) => c.x).reduce((a, b) => a + b) / corners.length,
  corners.map((c) => c.y).reduce((a, b) => a + b) / corners.length,
);

Set<String> _rounded(List<Point<double>> corners) => {
  for (final c in corners)
    '${c.x.toStringAsFixed(6)},${c.y.toStringAsFixed(6)}',
};
