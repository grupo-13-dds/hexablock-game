import 'package:adapters/presenters/cell_key.dart';
import 'package:adapters/presenters/cell_view.dart';
import 'package:adapters/presenters/hex_board_layout.dart';
import 'package:adapters/presenters/polygon.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/widgets/board_painter.dart';

/// A board of two cells, (0, 0) and (1, 0), drawn with the hex layout.
BoardPainter _board() => BoardPainter(
  cells: [
    for (var q = 0; q < 2; q++)
      CellView(
        CellKey(HexCoord(q, 0)),
        Polygon(const HexBoardLayout().cornersOf(HexCoord(q, 0))),
      ),
  ],
  fillOf: (_) => Colors.white,
  scale: 10,
  topLeft: Offset.zero,
);

void main() {
  group('BoardPainter', () {
    test('should_find_a_cell_by_its_key_when_the_board_holds_it', () {
      // Rule: PAT-10.
      // Arrange
      final board = _board();
      final center = const HexBoardLayout().cornersOf(const HexCoord(1, 0));

      // Act
      final found = board.centerOf(const CellKey(HexCoord(1, 0)));

      // Assert
      final expected = BoardPainter.toPixels(
        Polygon(center).center,
        10,
        Offset.zero,
      );
      expect(found, expected);
    });

    test('should_fail_loudly_when_no_cell_of_the_board_has_the_key', () {
      // Rule: PAT-10.
      // Arrange
      final board = _board();

      // Act
      Offset find() => board.centerOf(const CellKey(HexCoord(5, 5)));

      // Assert
      expect(find, throwsStateError);
    });
  });
}
