import 'dart:math';

import 'package:flutter/material.dart';

import 'i_cell_style.dart';

/// One playable game on the home screen: its id, its name, its color and
/// the screen it opens.
///
/// `main` builds one per game, with that game's screen already wired, so
/// the home screen lists games without knowing any of them (AGENTS.md,
/// rule 2). The id is the game's own (the one its progress is kept under),
/// so the home screen can remember which game it features.
final class GameEntry {
  /// Creates the entry of the game [id], titled [title], drawn in [color],
  /// that opens what [open] builds.
  const GameEntry({
    required this.id,
    required this.title,
    required this.color,
    required this.open,
  });

  /// The game's id.
  final String id;

  /// The game's name.
  final String title;

  /// The game's color on the home screen.
  final Color color;

  /// Builds the game's screen.
  final WidgetBuilder open;

  /// Opens the game's screen over the one [context] belongs to.
  void openFrom(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: open));

  /// The game's emblem, [size] pixels wide: four hexagons in its [color],
  /// drawn in [style] like the board's cells.
  Widget emblem(double size, ICellStyle style) => emblemOf(size, style, color);

  /// The emblem of four hexagons in [color], drawn in [style]; a game still
  /// being built shows it greyed.
  static Widget emblemOf(double size, ICellStyle style, Color color) =>
      CustomPaint(
        size: Size.square(size),
        painter: _EmblemPainter(style, color),
      );
}

/// Paints four pointy-top hexagons: two side by side and two below them.
final class _EmblemPainter extends CustomPainter {
  _EmblemPainter(this._style, this._color);

  final ICellStyle _style;
  final Color _color;

  /// The centers of the four hexagons, in hexagon radii.
  static final List<Offset> _centers = [
    Offset.zero,
    Offset(sqrt(3), 0),
    Offset(sqrt(3) / 2, 1.5),
    Offset(-sqrt(3) / 2, 1.5),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // The cluster is 2.5 √3 radii wide and 3.5 radii tall.
    final radius = min(size.width / (2.5 * sqrt(3)), size.height / 3.5);
    final origin = Offset(
      (size.width - 2.5 * sqrt(3) * radius) / 2 + sqrt(3) * radius,
      (size.height - 3.5 * radius) / 2 + radius,
    );
    for (final center in _centers) {
      final c = origin + center * radius;
      final hexagon = Path()
        ..addPolygon([
          for (var i = 0; i < 6; i++)
            c +
                Offset(
                  radius * cos(pi / 180 * (60 * i - 30)),
                  radius * sin(pi / 180 * (60 * i - 30)),
                ),
        ], true);
      _style.paintCell(canvas, hexagon, _color);
    }
  }

  @override
  bool shouldRepaint(_EmblemPainter oldDelegate) =>
      oldDelegate._style != _style || oldDelegate._color != _color;
}
