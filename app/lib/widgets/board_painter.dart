import 'dart:math';

import 'package:adapters/presenters/cell_key.dart';
import 'package:adapters/presenters/cell_view.dart';
import 'package:adapters/presenters/polygon.dart';
import 'package:flutter/material.dart';

import '../theme/game_theme.dart';
import 'cell_image_cache.dart';

/// Paints a board's cells, whatever the grid's shape.
///
/// It draws the polygon each `CellView` carries through a screen's
/// [CellImageCache], so hexagons, squares or triangles paint the same way,
/// each look drawn by the style once and copied after; the
/// board's shape comes from the layout `main` chose. Cells are in layout
/// units: [scale] turns one unit into pixels, and [topLeft] is the layout
/// point drawn at the canvas' corner.
/// A motion drawn over the board finds a cell by its key ([outlineOf],
/// [centerOf]) and draws it with [paintCell]. A cell may also carry a
/// label, such as a Merge tile's number, drawn on its center by
/// [paintLabel], so a motion that moves the cell moves its label with it.
final class BoardPainter extends CustomPainter {
  /// The share of the screen's width a board may take: the rest is an equal
  /// margin on each side, so the board never touches the screen's edges.
  static const double widthShare = 0.92;

  /// Creates the painter of [cells], each filled with [fillOf] its key and
  /// labeled with [labelOf] it.
  BoardPainter({
    required this.cells,
    required this.fillOf,
    required this.images,
    required this.scale,
    required this.topLeft,
    this.labelOf = _noLabel,
  });

  /// The cells to paint.
  final List<CellView> cells;

  /// The color of the cell named by a key.
  final Color Function(CellKey cell) fillOf;

  /// The images each cell is copied from; motions draw with them too.
  final CellImageCache images;

  /// The text drawn on the cell named by a key; an empty text draws
  /// nothing, as every cell has by default.
  final String Function(CellKey cell) labelOf;

  /// Pixels per layout unit.
  final double scale;

  /// The layout point at the canvas' top-left corner.
  final Offset topLeft;

  /// Each cell's polygon by its key, built once for this painter.
  late final Map<CellKey, Polygon> _polygons = {
    for (final cell in cells) cell.key: cell.polygon,
  };

  static String _noLabel(CellKey cell) => '';

  /// The smallest rectangle, in layout units, around every corner of
  /// [polygons].
  static Rect boundsOf(Iterable<Polygon> polygons) {
    final corners = [for (final polygon in polygons) ...polygon.corners];
    return Rect.fromLTRB(
      corners.map((c) => c.x).reduce(min),
      corners.map((c) => c.y).reduce(min),
      corners.map((c) => c.x).reduce(max),
      corners.map((c) => c.y).reduce(max),
    );
  }

  /// The smallest rectangle, in layout units, around every cell of [cells].
  static Rect boundsOfCells(List<CellView> cells) =>
      boundsOf([for (final cell in cells) cell.polygon]);

  /// The pixel, on a canvas painted with [scale] and [topLeft], of the
  /// layout point [point].
  static Offset toPixels(Point<double> point, double scale, Offset topLeft) =>
      Offset((point.x - topLeft.dx) * scale, (point.y - topLeft.dy) * scale);

  /// The layout point drawn at [pixel] on a canvas painted with [scale] and
  /// [topLeft].
  static Point<double> toLayout(Offset pixel, double scale, Offset topLeft) =>
      Point(pixel.dx / scale + topLeft.dx, pixel.dy / scale + topLeft.dy);

  /// The outline, in pixels, of [polygon] drawn with [scale] and [topLeft].
  static Path pathOf(Polygon polygon, double scale, Offset topLeft) => Path()
    ..addPolygon([
      for (final corner in polygon.corners) toPixels(corner, scale, topLeft),
    ], true);

  @override
  void paint(Canvas canvas, Size size) {
    for (final cell in cells) {
      paintCell(canvas, cell.key, fillOf(cell.key), label: labelOf(cell.key));
    }
  }

  /// Draws the cell named [cell] in [color] with [label] on it, moved
  /// [shift] pixels from its place; throws [StateError] as [outlineOf]
  /// does.
  void paintCell(
    Canvas canvas,
    CellKey cell,
    Color color, {
    String label = '',
    Offset shift = Offset.zero,
  }) => images.paint(
    canvas,
    [
      for (final corner in _polygonOf(cell).corners)
        toPixels(corner, scale, topLeft) + shift,
    ],
    color,
    label: label,
    paintLabel: (canvas, center) => paintLabel(canvas, label, center),
  );

  /// Draws [label] centred on [at], in white display type, shrunk to fit a
  /// cell; an empty label draws nothing.
  void paintLabel(Canvas canvas, String label, Offset at) {
    if (label.isEmpty) return;
    final side = scale * 1.2;
    final text = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: Colors.white,
          fontFamily: GameTheme.displayFont,
          fontVariations: const [FontVariation.weight(600)],
          fontSize: side * 0.6,
          shadows: [
            Shadow(
              color: const Color(0x99000000),
              offset: Offset(0, side * 0.04),
            ),
            const Shadow(color: Color(0x73000000), blurRadius: 6),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final shrink = min(1.0, side / text.width);
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(shrink);
    text.paint(canvas, Offset(-text.width / 2, -text.height / 2));
    canvas.restore();
    text.dispose();
  }

  /// The outline, in pixels, of the cell named [cell].
  ///
  /// Throws [StateError] when no cell of the board is named [cell]: every
  /// key a motion names comes from this board, so another is a bug.
  Path outlineOf(CellKey cell) => pathOf(_polygonOf(cell), scale, topLeft);

  /// The center, in pixels, of the cell named [cell]; throws [StateError]
  /// as [outlineOf] does.
  Offset centerOf(CellKey cell) =>
      toPixels(_polygonOf(cell).center, scale, topLeft);

  Polygon _polygonOf(CellKey cell) =>
      _polygons[cell] ?? (throw StateError('No cell of the board is $cell'));

  @override
  bool shouldRepaint(BoardPainter oldDelegate) =>
      oldDelegate.cells != cells ||
      oldDelegate.fillOf != fillOf ||
      oldDelegate.images != images ||
      oldDelegate.scale != scale ||
      oldDelegate.topLeft != topLeft ||
      oldDelegate.labelOf != labelOf;
}
