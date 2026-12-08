import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/game_theme.dart';
import '../theme/effects_scope.dart';

/// The gesture help's skin-colored pointing hand, as the approved design's
/// `Lines`, `Merge` and `Fit` boards draw it: a cartoon hand with its index
/// finger up, a dark line around it, a mint cuff and a soft shadow, and a
/// white ring that pulses at the fingertip when it touches the screen.
///
/// It is 44 by 56 pixels; [fingertip] is where it points, so a gesture
/// places the hand by that point.
final class PointingHand extends StatelessWidget {
  /// Creates the hand in [look], its ring at [tap] of its pulse (none
  /// outside 0 to 1).
  const PointingHand({super.key, required this.look, this.tap = 0});

  /// The colors it is drawn in.
  final GameTheme look;

  /// How far the ring's pulse has gone, from 0 (a touch) to 1 (faded out);
  /// no ring shows outside that.
  final double tap;

  /// The hand's size.
  static const Size size = Size(44, 56);

  /// Where the finger points, in the hand's own box.
  static const Offset fingertip = Offset(19, 1);

  /// The caption a gesture shows beside the hand, such as "Drag a piece
  /// onto the board": white on a dark pill with a mint rim, as the boards
  /// draw it.
  static Widget caption(String text, GameTheme look) =>
      Builder(builder: (context) => _captionBox(context, text, look));

  /// The caption's pill, its glow following the visual effects of
  /// [context].
  static Widget _captionBox(
    BuildContext context,
    String text,
    GameTheme look,
  ) => DecoratedBox(
    decoration: BoxDecoration(
      color: look.board.withValues(alpha: 0.9),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: look.accent),
      boxShadow: EffectsScope.glows(context, [
        BoxShadow(color: look.accent.withValues(alpha: 0.2), blurRadius: 8),
      ]),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: look.text,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => SizedBox.fromSize(
    size: size,
    child: CustomPaint(
      painter: _HandPainter(look, tap),
      // The hand only shows; a screen reader hears the caption.
      child: const ExcludeSemantics(child: SizedBox.expand()),
    ),
  );
}

/// Paints the hand from the design's drawing, in its 44 by 56 box.
final class _HandPainter extends CustomPainter {
  const _HandPainter(this._look, this._tap);

  final GameTheme _look;
  final double _tap;

  /// The rounded boxes the hand is made of: the thumb, the index finger,
  /// three bent fingers and the palm, as the design draws them.
  static final List<RRect> _parts = [
    RRect.fromLTRBR(14, 1, 24, 32, const Radius.circular(5)),
    RRect.fromLTRBR(22.5, 18, 31.5, 35, const Radius.circular(4.5)),
    RRect.fromLTRBR(29.5, 21, 38, 37, const Radius.circular(4.25)),
    RRect.fromLTRBR(36, 25, 43, 39, const Radius.circular(3.5)),
    RRect.fromLTRBR(10, 25, 43, 48, const Radius.circular(10)),
  ];

  /// The thumb, turned 28 degrees back around its middle.
  static final RRect _thumb = RRect.fromLTRBR(
    3,
    26,
    13,
    44,
    const Radius.circular(5),
  );

  static final RRect _cuff = RRect.fromLTRBR(
    12,
    45,
    42,
    55,
    const Radius.circular(3),
  );

  /// The hand's outline and the shadow under it.
  Path _shape() {
    final turn = Matrix4.identity()
      ..translateByDouble(8, 35, 0, 1)
      ..rotateZ(-28 * pi / 180)
      ..translateByDouble(-8, -35, 0, 1);
    final path = Path()
      ..addPath(Path()..addRRect(_thumb), Offset.zero, matrix4: turn.storage);
    for (final part in _parts) {
      path.addRRect(part);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final shape = _shape();
    canvas
      ..drawPath(
        shape.shift(const Offset(0, 4)),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.55)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      )
      ..drawPath(
        shape,
        Paint()
          ..color = _look.handOutline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawPath(shape, Paint()..color = _look.handSkin)
      ..drawPath(
        Path()
          ..moveTo(14, 40)
          ..cubicTo(20, 45, 32, 45, 40, 40),
        Paint()
          ..color = _look.handCrease
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      )
      ..drawRRect(
        RRect.fromLTRBR(16.5, 3.5, 21.5, 10, const Radius.circular(2.5)),
        Paint()..color = _look.handNail,
      )
      ..drawRRect(_cuff, Paint()..color = _look.accent)
      ..drawRRect(
        _cuff,
        Paint()
          ..color = _look.pressShadow
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    _paintRing(canvas);
  }

  /// The ring at the fingertip: it appears small, then grows and fades, as
  /// the design's `tap` keyframes do.
  void _paintRing(Canvas canvas) {
    if (_tap <= 0 || _tap >= 1) return;
    const peak = 0.3;
    // How far along the ring is before its peak, and after it.
    final rising = min(_tap / peak, 1.0);
    final fading = max(0.0, (_tap - peak) / (1 - peak));
    final opacity = 0.9 * (_tap < peak ? rising : 1 - fading);
    final scale = 0.4 + 0.4 * rising + 0.7 * fading;
    canvas.drawCircle(
      PointingHand.fingertip,
      12 * scale - 1.25,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85 * opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(_HandPainter oldDelegate) =>
      oldDelegate._tap != _tap || oldDelegate._look != _look;
}
