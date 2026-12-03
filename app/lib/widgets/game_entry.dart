import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/game_theme.dart';
import 'i_cell_style.dart';

/// One playable game on the home screen: its id, its name, its color, a
/// small preview of a board in play and the screen it opens.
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
    this.preview = const {},
    this.previewLabels = const {},
  });

  /// The game's id.
  final String id;

  /// The game's name.
  final String title;

  /// The game's color on the home screen.
  final Color color;

  /// Builds the game's screen.
  final WidgetBuilder open;

  /// The preview's filled cells: a cell's place in a hexagonal board of
  /// radius 3, counted row by row from the top (0 to 36), and its color.
  final Map<int, Color> preview;

  /// What the preview's cells show, such as Merge's numbers, by place.
  final Map<int, String> previewLabels;

  /// The game's preview, [size] pixels wide: a small board in [look], its
  /// [preview] cells filled.
  Widget previewIn(double size, GameTheme look) => CustomPaint(
    size: Size(size, size * 0.9),
    painter: _PreviewPainter(look, preview, previewLabels),
  );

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

/// Paints a hexagonal board of radius 3, its [_fills] in color with their
/// labels and the rest as empty cells.
final class _PreviewPainter extends CustomPainter {
  _PreviewPainter(this._look, this._fills, this._labels);

  final GameTheme _look;
  final Map<int, Color> _fills;
  final Map<int, String> _labels;

  static const int _radius = 3;

  @override
  void paint(Canvas canvas, Size size) {
    // A radius-3 board of pointy hexagons is 7 √3 radii wide and 11 tall.
    final r = min(size.width / (7 * sqrt(3)), size.height / 11);
    final middle = size.center(Offset.zero);
    var place = 0;
    for (var row = -_radius; row <= _radius; row++) {
      for (
        var q = max(-_radius, -_radius - row);
        q <= min(_radius, _radius - row);
        q++
      ) {
        final c = middle + Offset(sqrt(3) * r * (q + row / 2), 1.5 * r * row);
        final hexagon = Path()
          ..addPolygon([
            for (var i = 0; i < 6; i++)
              c +
                  Offset(
                    r * cos(pi / 180 * (60 * i - 30)),
                    r * sin(pi / 180 * (60 * i - 30)),
                  ),
          ], true);
        _look.cellStyle.paintCell(
          canvas,
          hexagon,
          _fills[place] ?? _look.emptyCell,
        );
        final label = _labels[place] ?? '';
        if (label.isNotEmpty) {
          final text = TextPainter(
            text: TextSpan(
              text: label,
              style: TextStyle(
                color: Colors.white,
                fontFamily: GameTheme.displayFont,
                fontSize: r * 0.8,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          text.paint(canvas, c - Offset(text.width / 2, text.height / 2));
          text.dispose();
        }
        place++;
      }
    }
  }

  @override
  bool shouldRepaint(_PreviewPainter oldDelegate) =>
      oldDelegate._look != _look ||
      oldDelegate._fills != _fills ||
      oldDelegate._labels != _labels;
}
