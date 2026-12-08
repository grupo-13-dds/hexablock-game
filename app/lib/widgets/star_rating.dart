import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/game_theme.dart';

/// A level's stars, drawn: [of] stars, the first [earned] lit in the
/// look's record color, with a soft glow and a darker 3D edge under them,
/// the rest dim outlines (FIT-12). The middle one is bigger and higher, as
/// the design's `Victoria` board draws them.
///
/// They stamp in one after another when the widget appears, as the
/// `Motion` board's stars do: each falls from 2.4 times its size, turning
/// back from -30°, with a strong overshoot (500 ms, 125 ms apart, after
/// 250 ms). When the phone asks for less motion, they show at once. A
/// screen reader hears "2 of 3 stars".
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
    duration: Duration(milliseconds: _total),
  );

  /// The wait before the first star, the time between two stars, and how
  /// long each star takes, in milliseconds.
  static const int _wait = 250;
  static const int _apart = 125;
  static const int _each = 500;

  /// How long all the stars take, in milliseconds.
  int get _total => _wait + _apart * (widget.of - 1) + _each;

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

  /// How far star [index] has stamped in, from 0 to 1 with an overshoot.
  double _stampOf(int index) {
    final start = (_wait + index * _apart) / _total;
    final t = ((_pop.value - start) * _total / _each).clamp(0.0, 1.0);
    return const Cubic(0.2, 1.8, 0.4, 1).transform(t);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${widget.earned} of ${widget.of} stars',
    child: AnimatedBuilder(
      animation: _pop,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < widget.of; i++)
            Padding(
              padding: EdgeInsets.only(
                left: 5,
                right: 5,
                top: _isMiddle(i) ? 0 : 12,
              ),
              child: _stamped(
                _stampOf(i),
                CustomPaint(
                  size: Size.square(_isMiddle(i) ? 62 : 50),
                  painter: _StarPainter(
                    lit: i < widget.earned,
                    color: i < widget.earned
                        ? widget.look.record
                        : widget.look.mutedText,
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );

  /// Whether star [index] is the middle one, drawn bigger and higher.
  bool _isMiddle(int index) => index * 2 == widget.of - 1;

  /// [star] as far as [stamp] has brought it: faded in, shrunk from 2.4
  /// times its size and turned back from -30°.
  static Widget _stamped(double stamp, Widget star) => Opacity(
    opacity: stamp.clamp(0.0, 1.0),
    child: Transform.rotate(
      angle: -30 * pi / 180 * (1 - stamp),
      child: Transform.scale(scale: 2.4 - 1.4 * stamp, child: star),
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
      final edge = Color.alphaBlend(
        const Color(0xFF000000).withValues(alpha: 0.4),
        color,
      );
      canvas
        ..drawPath(
          star,
          Paint()
            ..color = color.withValues(alpha: 0.35)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, outer * 0.3),
        )
        ..drawPath(star.shift(Offset(0, outer * 0.13)), Paint()..color = edge)
        ..drawPath(star, Paint()..color = color)
        ..drawPath(
          star,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = Color.alphaBlend(
              const Color(0xFFFFFFFF).withValues(alpha: 0.4),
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
