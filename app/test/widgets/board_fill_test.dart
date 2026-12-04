import 'dart:math';

import 'package:adapters/presenters/cell_key.dart';
import 'package:adapters/presenters/cell_view.dart';
import 'package:adapters/presenters/polygon.dart';
import 'package:domain/geometry/hex_coord.dart';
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
  });
}
