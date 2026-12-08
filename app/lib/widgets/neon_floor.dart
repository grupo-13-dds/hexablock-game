import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/game_theme.dart';

/// The neon grid floor under a screen, seen in perspective and fading
/// toward the horizon, as in a quiet arcade hall.
///
/// It is decoration: it ignores touches. While the look's visual effects
/// are on and the device lets apps animate, the grid slides slowly toward
/// the player, one square every 2.6 seconds; otherwise it stands still.
final class NeonFloor extends StatefulWidget {
  /// Creates the floor in [look], [height] pixels tall, at [opacity].
  const NeonFloor({
    super.key,
    required this.look,
    this.height = 260,
    this.opacity = 0.3,
  });

  /// The colors it is drawn in, and whether its effects are on.
  final GameTheme look;

  /// How tall the floor is, from the screen's bottom edge.
  final double height;

  /// How strongly the floor shows.
  final double opacity;

  @override
  State<NeonFloor> createState() => _NeonFloorState();
}

final class _NeonFloorState extends State<NeonFloor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _slide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  bool _stillByDevice = false;

  @override
  void initState() {
    super.initState();
    widget.look.effects.addListener(_follow);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stillByDevice = MediaQuery.disableAnimationsOf(context);
    _follow();
  }

  @override
  void didUpdateWidget(NeonFloor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.look.effects != widget.look.effects) {
      oldWidget.look.effects.removeListener(_follow);
      widget.look.effects.addListener(_follow);
      _follow();
    }
  }

  /// Slides the grid while the effects are on and the device allows it.
  void _follow() {
    if (widget.look.effects.value && !_stillByDevice) {
      if (!_slide.isAnimating) _slide.repeat();
    } else {
      _slide.stop();
    }
  }

  @override
  void dispose() {
    widget.look.effects.removeListener(_follow);
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Opacity(
      opacity: widget.opacity,
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: CustomPaint(
          painter: _FloorPainter(_slide, widget.look.floorLine),
        ),
      ),
    ),
  );
}

/// Paints the grid: lines running to a vanishing point above the floor,
/// and crossing lines closer together toward the horizon.
final class _FloorPainter extends CustomPainter {
  _FloorPainter(this._slide, this._line) : super(repaint: _slide);

  final Animation<double> _slide;
  final Color _line;

  /// The squares across the floor's near edge, and along its depth.
  static const int _across = 14;
  static const int _deep = 9;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = 2
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_line.withValues(alpha: 0), _line],
        stops: const [0, 0.75],
      ).createShader(Offset.zero & size);
    final vanishing = Offset(size.width / 2, -size.height * 0.6);
    final spread = size.width * 2.2;
    for (var i = 0; i <= _across; i++) {
      final x = size.width / 2 - spread / 2 + spread * i / _across;
      canvas.drawLine(vanishing, Offset(x, size.height), paint);
    }
    // Depth runs from 0 at the horizon to 1 at the near edge; squares get
    // deeper toward the player, and slide toward them as [_slide] runs.
    for (var j = 0; j < _deep; j++) {
      final depth = (j + _slide.value) / _deep;
      final y = size.height * pow(depth, 2.2);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_FloorPainter oldDelegate) => oldDelegate._line != _line;
}
