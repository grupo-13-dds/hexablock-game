import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/game_theme.dart';
import 'decorative_loop.dart';

/// The confetti that falls over a won match: small neon strips in the
/// look's bright colors, each falling and spinning at its own pace, as the
/// design's `Victoria` board shows them.
///
/// It is a decorative loop: it falls only while the look's effects are on
/// and the device lets apps animate, and shows nothing otherwise. It
/// ignores touches.
final class Confetti extends StatelessWidget {
  /// Creates the confetti in [look].
  const Confetti({super.key, required this.look});

  /// The colors it is drawn in, and whether its effects are on.
  final GameTheme look;

  /// How long the loop takes: every strip falls a whole number of times in
  /// it, so the loop starts again without a jump.
  static const Duration _period = Duration(seconds: 12);

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: DecorativeLoop(
      effects: look.effects,
      period: _period,
      builder: (context, progress, running) => running
          ? CustomPaint(
              size: Size.infinite,
              painter: _ConfettiPainter(progress, [
                look.accent,
                look.record,
                look.magenta,
                look.scoreGlow,
                look.streak,
              ]),
            )
          : const SizedBox.shrink(),
    ),
  );
}

/// Paints the strips where [_progress] puts them.
final class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this._progress, this._colors) : super(repaint: _progress);

  final Animation<double> _progress;
  final List<Color> _colors;

  static const int _strips = 18;

  /// How many times each kind of strip falls in one loop: 12 s over 3, 4
  /// and 6 s.
  static const List<int> _falls = [4, 3, 2];

  @override
  void paint(Canvas canvas, Size size) {
    final travel = size.height + 40;
    for (var i = 0; i < _strips; i++) {
      final width = 6.0 + (i % 3) * 3;
      final height = 10.0 + (i % 4) * 3;
      final color = _colors[i % _colors.length];
      // Each strip starts at its own point of its fall, so they do not
      // fall in step.
      final fallen =
          (_progress.value * _falls[i % _falls.length] + i * 0.37) % 1;
      final x = (i * 53) % 380 / 380 * size.width;
      final y = -20 + fallen * travel;
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(fallen * 4 * pi);
      final strip = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: width, height: height),
        const Radius.circular(2),
      );
      canvas
        ..drawRRect(
          strip,
          Paint()
            ..color = color.withValues(alpha: 0.5)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        )
        ..drawRRect(strip, Paint()..color = color)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) =>
      oldDelegate._colors != _colors;
}
