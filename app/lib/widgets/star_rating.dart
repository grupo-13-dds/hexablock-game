import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/game_theme.dart';

/// A level's stars, drawn: [of] stars, the first [earned] lit and glowing
/// in the look's accent, the rest dim outlines (FIT-12).
///
/// They pop in one after another when the widget appears; when the phone
/// asks for less motion, they show at once. A screen reader hears "2 of 3
/// stars".
final class StarRating extends StatefulWidget {
  /// Creates the rating of [earned] stars out of [of], drawn in [look].
  const StarRating({
    super.key,
    required this.earned,
    required this.look,
    this.of = 3,
  });

  /// How many stars the level gave.
  final int earned;

  /// How many stars a level can give.
  final int of;

  /// The colors the stars are drawn in.
  final GameTheme look;

  @override
  State<StarRating> createState() => _StarRatingState();
}

final class _StarRatingState extends State<StarRating>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pop.value = 1;
    } else if (!_pop.isAnimating && _pop.value == 0) {
      _pop.forward();
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  /// How far star [index] has popped in: the stars start evenly spread over
  /// the animation, each taking 0.45 of it, and overshoot a little.
  double _scaleOf(int index) {
    final start = index * (1 - 0.45) / max(1, widget.of - 1);
    final t = ((_pop.value - start) / 0.45).clamp(0.0, 1.0);
    return Curves.easeOutBack.transform(t);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${widget.earned} of ${widget.of} stars',
    child: AnimatedBuilder(
      animation: _pop,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < widget.of; i++)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 6,
                vertical: i == 1 ? 0 : 14,
              ),
              child: Transform.scale(
                scale: _scaleOf(i),
                child: CustomPaint(
                  size: Size.square(i == 1 ? 72 : 56),
                  painter: _StarPainter(
                    lit: i < widget.earned,
                    color: i < widget.earned
                        ? widget.look.accent
                        : widget.look.mutedText,
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// One five-pointed star: lit with a glow, or a dim outline.
final class _StarPainter extends CustomPainter {
  _StarPainter({required this.lit, required this.color});

  final bool lit;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outer = size.shortestSide / 2;
    final inner = outer * 0.45;
    final star = Path();
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? outer : inner;
      final angle = -pi / 2 + i * pi / 5;
      final point = center + Offset(cos(angle), sin(angle)) * radius;
      if (i == 0) {
        star.moveTo(point.dx, point.dy);
      } else {
        star.lineTo(point.dx, point.dy);
      }
    }
    star.close();
    if (lit) {
      canvas
        ..drawPath(
          star,
          Paint()
            ..color = color.withValues(alpha: 0.6)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, outer * 0.25),
        )
        ..drawPath(star, Paint()..color = color)
        ..drawPath(
          star,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = Color.alphaBlend(
              const Color(0xFFFFFFFF).withValues(alpha: 0.5),
              color,
            ),
        );
    } else {
      canvas.drawPath(
        star,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = color.withValues(alpha: 0.5),
      );
    }
  }

  @override
  bool shouldRepaint(_StarPainter oldDelegate) =>
      oldDelegate.lit != lit || oldDelegate.color != color;
}
