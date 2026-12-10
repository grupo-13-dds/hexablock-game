import 'dart:math';

import 'package:adapters/presenters/cell_key.dart';
import 'package:adapters/presenters/cell_view.dart';
import 'package:flutter/material.dart';

import '../theme/game_theme.dart';
import 'board_painter.dart';
import 'cell_image_cache.dart';
import 'i_cell_style.dart';

/// One playable game on the home screen: its id, its name, its color, a
/// preview of its board in play and the screen it opens.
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
    this.previewCells = const [],
    this.previewFills = const {},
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

  /// The cells of the preview's board: the game's own board shape, laid
  /// out by the same layout as its screen.
  final List<CellView> previewCells;

  /// The preview's filled cells and their colors; the others are empty.
  final Map<CellKey, Color> previewFills;

  /// What the preview's cells show, such as Merge's numbers.
  final Map<CellKey, String> previewLabels;

  /// The game's preview, at most [size] pixels on each side: its board
  /// drawn by the same painter as its screen, in [look], its cells copied
  /// from [images].
  Widget previewIn(double size, GameTheme look, CellImageCache images) {
    if (previewCells.isEmpty) return emblem(size * 0.6, look.cellStyle);
    final bounds = BoardPainter.boundsOfCells(previewCells);
    final scale = min(size / bounds.width, size * 0.8 / bounds.height);
    return CustomPaint(
      size: bounds.size * scale,
      painter: BoardPainter(
        cells: previewCells,
        fillOf: (cell) => previewFills[cell] ?? look.emptyCell,
        labelOf: (cell) => previewLabels[cell] ?? '',
        images: images,
        scale: scale,
        topLeft: bounds.topLeft,
      ),
    );
  }

  /// Opens the game's screen over the one [context] belongs to.
  Future<void> openFrom(BuildContext context) =>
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
