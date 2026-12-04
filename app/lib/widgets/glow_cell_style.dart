import 'dart:typed_data';

import 'package:flutter/painting.dart';

import 'i_cell_style.dart';

/// The Neon Arcade cell: dark glass tinted with the cell's color, a lit
/// outline in that color with a soft glow (two faint wide strokes, cheap
/// to draw), and a brighter core.
///
/// Everything is built from the outline, shrunk a little toward its
/// center so neighbours' outlines never touch, so any cell shape works.
/// The whole cell is first laid in [ground], and the glow is kept inside
/// the cell's outline, so painting a cell again, as a motion does, hides
/// everything it showed before, glow included.
final class GlowCellStyle implements ICellStyle {
  /// Creates the style, its glass laid on [ground], the board's color.
  const GlowCellStyle({required this.ground});

  /// The board's color, under the tinted glass.
  final Color ground;

  /// How much of the cell's color tints the glass.
  static const double _tint = 0.22;

  /// The share of the cell its drawn outline takes, around its center.
  static const double _inset = 0.88;

  /// The share of the cell its bright core takes, around its center.
  static const double _core = 0.46;

  @override
  void paintCell(Canvas canvas, Path outline, Color color) {
    final bounds = outline.getBounds();
    final line = bounds.shortestSide * 0.075;
    final shape = _shrunk(outline, bounds.center, _inset);
    final light = Color.alphaBlend(
      const Color(0xFFFFFFFF).withValues(alpha: 0.25),
      color,
    );
    canvas
      ..save()
      ..clipPath(outline)
      ..drawPath(outline, Paint()..color = ground)
      ..drawPath(
        shape,
        Paint()
          ..color = Color.alphaBlend(color.withValues(alpha: _tint), ground),
      )
      ..drawPath(
        _shrunk(outline, bounds.center, _core),
        Paint()..color = light.withValues(alpha: 0.45),
      )
      // The glow is two wide, faint strokes rather than a blur: a blur on
      // every cell made each frame of a busy board costly.
      ..drawPath(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = line * 3.2
          ..color = color.withValues(alpha: 0.16),
      )
      ..drawPath(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = line * 2
          ..color = color.withValues(alpha: 0.32),
      )
      ..drawPath(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = line
          ..color = light,
      )
      ..restore();
  }

  /// [outline] scaled by [share] around [center].
  static Path _shrunk(Path outline, Offset center, double share) =>
      outline.transform(
        Float64List.fromList([
          share, 0, 0, 0, //
          0, share, 0, 0, //
          0, 0, 1, 0, //
          center.dx * (1 - share), center.dy * (1 - share), 0, 1,
        ]),
      );
}
