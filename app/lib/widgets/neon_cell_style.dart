import 'dart:typed_data';
import 'dart:ui';

import 'i_cell_style.dart';

/// The neon 2.5D cell of the approved design's visual system: a dark
/// copy under the cell gives it volume, a lit ring brighter on top frames
/// it, tinted glass sinks inside the ring, a core holds the color, and a
/// soft glow surrounds it all.
///
/// Every layer is built from the outline, shrunk toward its center, so any
/// cell shape works. The whole cell is first laid in [ground] and every
/// layer, glow included, is kept inside the outline, so painting a cell
/// again, as a motion does, hides everything it showed before.
/// With [blurredGlow] the glow is a real blur; without it, two wide faint
/// strokes stand in for it, cheap to draw on a busy board.
final class NeonCellStyle implements ICellStyle {
  /// Creates the style, its glass laid on [ground], the board's color, and
  /// its glow blurred when [blurredGlow].
  const NeonCellStyle({required this.ground, required this.blurredGlow});

  /// The board's color, under the tinted glass.
  final Color ground;

  /// Whether the glow is a real blur rather than two faint strokes.
  final bool blurredGlow;

  /// The share of the cell the lit ring takes, around its center.
  static const double _ring = 0.9;

  /// The share of the cell the tinted glass takes.
  static const double _glass = 0.74;

  /// The share of the cell the core takes.
  static const double _core = 0.42;

  /// How far below the ring its dark copy lies, in cell widths.
  static const double _volume = 0.06;

  /// How far the ring is lifted, in cell heights, to make room for its copy.
  static const double _lift = 0.025;

  static const Color _white = Color(0xFFFFFFFF);
  static const Color _black = Color(0xFF000000);

  @override
  void paintCell(Canvas canvas, Path outline, Color color) {
    final bounds = outline.getBounds();
    final lift = Offset(0, -bounds.height * _lift);
    final ring = _shrunk(outline, bounds.center, _ring).shift(lift);
    final ringBounds = ring.getBounds();
    canvas
      ..save()
      ..clipPath(outline)
      ..drawPath(outline, Paint()..color = ground)
      ..drawPath(
        ring.shift(Offset(0, bounds.width * _volume)),
        Paint()
          ..color = Color.alphaBlend(_black.withValues(alpha: 0.62), color),
      );
    _paintGlow(canvas, ring, color, bounds.width);
    canvas
      ..drawPath(
        ring,
        Paint()
          ..shader = _vertical(
            ringBounds,
            [
              Color.alphaBlend(_white.withValues(alpha: 0.5), color),
              color,
              Color.alphaBlend(_black.withValues(alpha: 0.3), color),
            ],
            const [0, 0.5, 1],
          ),
      )
      ..drawPath(
        _shrunk(outline, bounds.center, _glass).shift(lift),
        Paint()
          ..shader = _vertical(ringBounds, [
            _tinted(color, 0.10),
            _tinted(color, 0.32),
          ]),
      )
      ..drawPath(
        _shrunk(outline, bounds.center, _core).shift(lift),
        Paint()
          ..shader = _vertical(ringBounds, [
            _tinted(color, 0.64),
            _tinted(color, 0.40),
          ]),
      )
      ..restore();
  }

  /// The soft glow around [ring], a tenth of the cell's [width] wide.
  void _paintGlow(Canvas canvas, Path ring, Color color, double width) {
    if (blurredGlow) {
      canvas.drawPath(
        ring,
        Paint()
          ..color = color.withValues(alpha: 0.35)
          ..maskFilter = MaskFilter.blur(BlurStyle.outer, width * 0.05),
      );
      return;
    }
    canvas
      ..drawPath(
        ring,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width * 0.1
          ..color = color.withValues(alpha: 0.12),
      )
      ..drawPath(
        ring,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width * 0.05
          ..color = color.withValues(alpha: 0.22),
      );
  }

  /// [color] at [share] over the ground, as the design's glass mixes it.
  Color _tinted(Color color, double share) =>
      Color.alphaBlend(color.withValues(alpha: share), ground);

  /// A top-to-bottom gradient of [colors] across [bounds].
  static Shader _vertical(
    Rect bounds,
    List<Color> colors, [
    List<double> stops = const [0, 1],
  ]) => Gradient.linear(bounds.topCenter, bounds.bottomCenter, colors, stops);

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
