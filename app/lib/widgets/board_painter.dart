import 'dart:math';

import 'package:adapters/presenters/cell_view.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:flutter/material.dart';

/// Paints cells as filled polygons, whatever the grid's shape.
///
/// It draws the corners each `CellView` carries, so hexagons, squares or
/// triangles paint the same way; the board's shape comes from the layout
/// `main` chose. Cells are in layout units: [scale] turns one unit into
/// pixels, and [topLeft] is the layout point drawn at the canvas' corner.
final class BoardPainter extends CustomPainter {
  /// The share of the screen's width a board may take: the rest is an equal
  /// margin on each side, so the board never touches the screen's edges.
  static const double widthShare = 0.92;

  /// Creates the painter of [cells], each filled with [fillOf] its
  /// coordinate.
  BoardPainter({
    required this.cells,
    required this.fillOf,
    required this.scale,
    required this.topLeft,
  });

  /// The cells to paint.
  final List<CellView> cells;

  /// The color of the cell at a coordinate.
  final Color Function(ICoord cell) fillOf;

  /// Pixels per layout unit.
  final double scale;

  /// The layout point at the canvas' top-left corner.
  final Offset topLeft;

  /// The smallest rectangle, in layout units, around every corner of
  /// [cells].
  static Rect boundsOf(List<CellView> cells) {
    final corners = [for (final cell in cells) ...cell.corners];
    return Rect.fromLTRB(
      corners.map((c) => c.x).reduce(min),
      corners.map((c) => c.y).reduce(min),
      corners.map((c) => c.x).reduce(max),
      corners.map((c) => c.y).reduce(max),
    );
  }

  /// The pixel, on a canvas painted with [scale] and [topLeft], of the
  /// layout point [point].
  static Offset toPixels(Point<double> point, double scale, Offset topLeft) =>
      Offset((point.x - topLeft.dx) * scale, (point.y - topLeft.dy) * scale);

  /// The layout point drawn at [pixel] on a canvas painted with [scale] and
  /// [topLeft].
  static Point<double> toLayout(Offset pixel, double scale, Offset topLeft) =>
      Point(pixel.dx / scale + topLeft.dx, pixel.dy / scale + topLeft.dy);

  @override
  void paint(Canvas canvas, Size size) {
    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.black26;
    for (final cell in cells) {
      final outline = Path()
        ..addPolygon([
          for (final corner in cell.corners) toPixels(corner, scale, topLeft),
        ], true);
      canvas
        ..drawPath(outline, Paint()..color = fillOf(cell.coord))
        ..drawPath(outline, border);
    }
  }

  @override
  bool shouldRepaint(BoardPainter oldDelegate) =>
      oldDelegate.cells != cells ||
      oldDelegate.fillOf != fillOf ||
      oldDelegate.scale != scale ||
      oldDelegate.topLeft != topLeft;
}
