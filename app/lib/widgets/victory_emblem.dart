import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/game_theme.dart';
import 'decorative_loop.dart';
import '../theme/effects_scope.dart';

/// The trophy on top of the victory pop-up: a big lit hexagon in the
/// look's record color with a glowing star in it, over mint rays that turn
/// slowly, as the design's `Victoria` board draws it.
///
/// The hexagon pops in, growing from 0.3 and turning back from -20° with
/// an overshoot (700 ms); with `MediaQuery.disableAnimations` it shows at
/// once. The rays are a decorative loop (one turn every 14 s), so they
/// stand still while the effects are off or the device asks for less
/// motion.
final class VictoryEmblem extends StatefulWidget {
  /// Creates the emblem drawn in [look].
  const VictoryEmblem({super.key, required this.look});

  /// The colors it is drawn in, and whether its effects are on.
  final GameTheme look;

  /// How tall the emblem is, rays included.
  static const double height = 220;

  @override
  State<VictoryEmblem> createState() => _VictoryEmblemState();
}

final class _VictoryEmblemState extends State<VictoryEmblem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  late final Animation<double> _popped = CurvedAnimation(
    parent: _pop,
    curve: const Cubic(0.2, 1.6, 0.4, 1),
  );

  /// How wide the hexagon is; it is 1.1547 times as tall.
  static const double _hexWidth = 120;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pop.value = 1;
    } else if (_pop.isDismissed) {
      _pop.forward();
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = widget.look;
    return ExcludeSemantics(
      child: SizedBox(
        height: VictoryEmblem.height,
        child: Stack(
          alignment: Alignment.center,
          children: [
            DecorativeLoop(
              effects: look.effects,
              period: const Duration(seconds: 14),
              builder: (context, turn, running) => RotationTransition(
                turns: turn,
                child: CustomPaint(
                  size: const Size.square(VictoryEmblem.height),
                  painter: _RaysPainter(look.accent),
                ),
              ),
            ),
            AnimatedBuilder(
              animation: _popped,
              builder: (context, hexagon) => Opacity(
                opacity: _pop.value,
                child: Transform.rotate(
                  angle: -20 * pi / 180 * (1 - _popped.value),
                  child: Transform.scale(
                    scale: 0.3 + 0.7 * _popped.value,
                    child: hexagon,
                  ),
                ),
              ),
              child: SizedBox(
                width: _hexWidth,
                height: _hexWidth * 1.1547,
                child: CustomPaint(
                  painter: _HexagonPainter(look),
                  child: Center(
                    child: Icon(
                      Icons.star_rounded,
                      size: 58,
                      color: look.record,
                      shadows: EffectsScope.glows(context, [
                        Shadow(
                          color: look.record.withValues(alpha: 0.8),
                          blurRadius: 8,
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Paints the rays: twelve thin wedges in [color], strongest near the
/// middle and fading out toward the edge.
final class _RaysPainter extends CustomPainter {
  _RaysPainter(this.color);

  final Color color;

  static const int _rays = 12;
  static const double _wedge = 10 * pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final faint = color.withValues(alpha: 0.12);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [faint, faint, faint.withValues(alpha: 0)],
        stops: const [0, 0.3, 0.7],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    final circle = Rect.fromCircle(center: center, radius: radius);
    for (var i = 0; i < _rays; i++) {
      canvas.drawArc(circle, i * 2 * pi / _rays, _wedge, true, paint);
    }
  }

  @override
  bool shouldRepaint(_RaysPainter oldDelegate) => oldDelegate.color != color;
}

/// Paints the trophy's hexagon, pointy side up, as the look draws a cell,
/// in its record color.
final class _HexagonPainter extends CustomPainter {
  _HexagonPainter(this.look);

  final GameTheme look;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.height / 2;
    final hexagon = Path();
    for (var i = 0; i < 6; i++) {
      final angle = -pi / 2 + i * pi / 3;
      final corner = center + Offset(cos(angle), sin(angle)) * radius;
      if (i == 0) {
        hexagon.moveTo(corner.dx, corner.dy);
      } else {
        hexagon.lineTo(corner.dx, corner.dy);
      }
    }
    hexagon.close();
    look.cellStyle.paintCell(canvas, hexagon, look.record);
  }

  @override
  bool shouldRepaint(_HexagonPainter oldDelegate) => oldDelegate.look != look;
}
