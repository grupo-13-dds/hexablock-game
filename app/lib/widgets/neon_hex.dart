import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/game_theme.dart';
import 'i_cell_style.dart';

/// One pointy-top hexagon drawn as a board cell is, in the look's cell
/// style and in [color], with [child] centered on it: a player's avatar
/// with their initials, or a level with its number.
///
/// It is [width] pixels wide and as tall as a regular hexagon of that
/// width. It follows the look's visual effects as the board's cells do.
final class NeonHex extends StatelessWidget {
  /// Creates the hexagon [width] wide in [color], drawn in [look], with
  /// [child] on it.
  const NeonHex({
    super.key,
    required this.width,
    required this.color,
    required this.look,
    this.child = const SizedBox.shrink(),
  });

  /// How wide it is.
  final double width;

  /// The cell's color.
  final Color color;

  /// The look whose cell style draws it.
  final GameTheme look;

  /// What shows on it.
  final Widget child;

  /// How tall a pointy-top hexagon [width] wide is.
  static double heightOf(double width) => width / cos(pi / 6);

  /// The outline of a pointy-top hexagon filling [size] across.
  static Path outline(Size size) {
    final radius = size.width / 2 / cos(pi / 6);
    final center = size.center(Offset.zero);
    return Path()..addPolygon([
      for (var k = 0; k < 6; k++)
        center +
            Offset(
              radius * cos(pi / 180 * (60 * k - 90)),
              radius * sin(pi / 180 * (60 * k - 90)),
            ),
    ], true);
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: heightOf(width),
    child: ValueListenableBuilder<bool>(
      valueListenable: look.effects,
      builder: (context, _, child) => CustomPaint(
        painter: _HexPainter(look.cellStyle, color),
        child: child,
      ),
      child: Center(child: child),
    ),
  );
}

/// Paints one hexagon in [_style] and [_color].
final class _HexPainter extends CustomPainter {
  _HexPainter(this._style, this._color);

  final ICellStyle _style;
  final Color _color;

  @override
  void paint(Canvas canvas, Size size) =>
      _style.paintCell(canvas, NeonHex.outline(size), _color);

  @override
  bool shouldRepaint(_HexPainter oldDelegate) => true;
}
