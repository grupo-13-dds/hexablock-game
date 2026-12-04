import 'dart:math';

import 'package:adapters/presenters/cell_key.dart';
import 'package:adapters/presenters/cell_view.dart';
import 'package:adapters/presenters/polygon.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/widgets/board_fill.dart';

/// A square cell keyed [key], centred at height [y].
CellView _cellAt(CellKey key, double y) => CellView(
  key,
  Polygon([
    Point(0.0, y - 1),
    Point(2.0, y - 1),
    Point(2.0, y + 1),
    Point(0.0, y + 1),
  ]),
);

final _top = CellKey(const HexCoord(0, 0));
final _bottom = CellKey(const HexCoord(0, 1));

void main() {
  group('BoardFill', () {
    test('should_fill_the_bottom_row_first_when_the_fill_starts', () {
      // Rule: LIN-09.
      // Arrange
      final fill = BoardFill([_cellAt(_top, 0), _cellAt(_bottom, 10)]);

      // Act
      final covered = [fill.covers(_bottom, 0.5), fill.covers(_top, 0.5)];

      // Assert
      expect(covered, [true, false]);
    });

    test('should_fill_every_row_when_the_fill_ends', () {
      // Rule: LIN-09.
      // Arrange
      final fill = BoardFill([_cellAt(_top, 0), _cellAt(_bottom, 10)]);

      // Act
      final covered = [fill.covers(_bottom, 1), fill.covers(_top, 1)];

      // Assert
      expect(covered, [true, true]);
    });

    test('should_fill_nothing_when_the_fill_has_not_started', () {
      // Rule: LIN-09.
      // Arrange
      final fill = BoardFill([_cellAt(_top, 0), _cellAt(_bottom, 10)]);

      // Act
      final covered = fill.covers(_bottom, 0);

      // Assert
      expect(covered, isFalse);
    });

    test('should_color_each_cell_by_its_row_when_the_fill_covers_it', () {
      // Rule: LIN-09.
      // Arrange
      final fill = BoardFill([_cellAt(_top, 0), _cellAt(_bottom, 10)]);
      const rowColors = [Color(0xFF000001), Color(0xFF000002)];
      Color colorAt(CellKey cell) => fill.colorOf(
        cell,
        1,
        unfilled: const Color(0xFFFFFFFF),
        rowColor: (row) => rowColors[row],
      );

      // Act
      final colors = [colorAt(_bottom), colorAt(_top)];

      // Assert
      expect(colors, rowColors);
    });

    test('should_leave_a_cell_unfilled_when_it_is_not_on_the_board', () {
      // Rule: LIN-09.
      // Arrange
      final fill = BoardFill([_cellAt(_bottom, 10)]);
      const unfilled = Color(0xFFFFFFFF);

      // Act
      final color = fill.colorOf(
        _top,
        1,
        unfilled: unfilled,
        rowColor: (row) => const Color(0xFF000001),
      );

      // Assert
      expect(color, unfilled);
    });
  });
}
