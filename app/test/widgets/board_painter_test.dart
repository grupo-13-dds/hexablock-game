import 'package:adapters/presenters/cell_key.dart';
import 'package:adapters/presenters/cell_view.dart';
import 'package:adapters/presenters/hex_board_layout.dart';
import 'package:adapters/presenters/polygon.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'dart:math' show Point;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/widgets/board_painter.dart';
import 'package:hexablock/widgets/cell_image_cache.dart';
import 'package:hexablock/widgets/i_cell_style.dart';
import 'package:hexablock/widgets/neon_cell_style.dart';

/// A board of two cells, (0, 0) and (1, 0), drawn with the hex layout
/// unless [cells] are given.
BoardPainter _board({
  ICellStyle style = const NeonCellStyle(
    ground: Colors.black,
    blurredGlow: true,
  ),
  List<CellView> cells = const [],
}) => BoardPainter(
  images: CellImageCache(style: style, effects: ValueNotifier(true)),
  cells: cells.isNotEmpty
      ? cells
      : [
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

    test('should_draw_a_look_through_its_style_once_when_cells_share_it', () {
      // Rule: GEN-08.
      // Arrange
      final style = _FakeCellStyle();
      final recorder = PictureRecorder();

      // Act
      _board(style: style).paint(Canvas(recorder), const Size(40, 20));
      recorder.endRecording().dispose();

      // Assert
      expect(style.colors, [Colors.white]);
    });

    test('should_draw_each_shape_through_its_style_when_the_cells_differ', () {
      // Rule: GEN-08.
      // Arrange
      final style = _FakeCellStyle();
      final recorder = PictureRecorder();
      final up = Polygon(const [
        Point(0.0, 1.0),
        Point(0.5, 0.0),
        Point(1.0, 1.0),
      ]);
      final down = Polygon(const [
        Point(0.5, 0.0),
        Point(1.0, 1.0),
        Point(1.5, 0.0),
      ]);
      final board = _board(
        style: style,
        cells: [
          CellView(const CellKey(HexCoord(0, 0)), up),
          CellView(const CellKey(HexCoord(1, 0)), down),
        ],
      );

      // Act
      board.paint(Canvas(recorder), const Size(20, 10));
      recorder.endRecording().dispose();

      // Assert
      expect(style.colors, [Colors.white, Colors.white]);
    });
  });
}

/// Writes down the color of each cell it is asked to draw.
final class _FakeCellStyle implements ICellStyle {
  final List<Color> colors = [];

  @override
  void paintCell(Canvas canvas, Path outline, Color color) => colors.add(color);
}
