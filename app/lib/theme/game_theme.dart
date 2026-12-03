import 'package:flutter/material.dart';

import '../widgets/glow_cell_style.dart';
import '../widgets/i_cell_style.dart';

/// Every color the app's screens draw with, in one look.
///
/// Built once in `main`, which gives it to every screen and to the app's
/// Material theme ([materialTheme]), so no screen keeps colors of its own;
/// a screen built on its own, as in a test, draws in [neonArcade]. Each
/// game's pieces keep their own list, in the order its rules name them:
/// Lines' six colors follow LIN-03 (red, orange, yellow, green, blue,
/// purple). [neonArcade] is the look the team chose on 2026-12-02: a violet
/// arcade glow, glass hexagons with lit outlines and mint accents, inspired
/// by casual block-puzzle games and credited in the settings pop-up.
final class GameTheme {
  /// Creates a look from its colors.
  const GameTheme({
    required this.screen,
    required this.board,
    required this.boardRim,
    required this.emptyCell,
    required this.cellEdge,
    required this.linesPieces,
    required this.fitPieces,
    required this.mergeTiles,
    required this.accent,
    required this.card,
    required this.text,
    required this.mutedText,
    required this.cellStyle,
  });

  /// The Neon Arcade look.
  static const GameTheme neonArcade = GameTheme(
    screen: RadialGradient(
      center: Alignment.topCenter,
      radius: 1.4,
      colors: [Color(0xFF3A1A6E), Color(0xFF170B33), Color(0xFF0B0618)],
      stops: [0, 0.55, 1],
    ),
    board: Color(0xFF0E0721),
    boardRim: Color(0xFF5B3AA8),
    emptyCell: Color(0xFF1A0F38),
    cellEdge: Color(0xFF3A2670),
    linesPieces: [
      Color(0xFFFF3D6E),
      Color(0xFFFF9A3D),
      Color(0xFFFFE83D),
      Color(0xFF3DFF8A),
      Color(0xFF3DD2FF),
      Color(0xFFC46BFF),
    ],
    fitPieces: [
      Color(0xFF3DFFD0),
      Color(0xFFFF9A3D),
      Color(0xFF6B7BFF),
      Color(0xFFFF3D9A),
      Color(0xFF9DFF3D),
      Color(0xFFFFD23D),
      Color(0xFF3DD2FF),
      Color(0xFFA64DFF),
    ],
    mergeTiles: [
      Color(0xFF3DD2FF),
      Color(0xFF3DA8FF),
      Color(0xFF3DFFD0),
      Color(0xFF3DFF8A),
      Color(0xFF9DFF3D),
      Color(0xFFFFE83D),
      Color(0xFFFFC23D),
      Color(0xFFFF9A3D),
      Color(0xFFFF6B3D),
      Color(0xFFFF3D6E),
      Color(0xFFC46BFF),
    ],
    accent: Color(0xFF3DFFD0),
    card: Color(0xFF241347),
    text: Color(0xFFF3ECFF),
    mutedText: Color(0xFFB9A6FF),
    cellStyle: GlowCellStyle(ground: Color(0xFF0E0721)),
  );

  /// The app's font, set heavier for display text: titles, scores, game
  /// names and tile numbers.
  static const String displayFont = 'Fredoka';

  /// The ground every screen is painted on.
  final Gradient screen;

  /// The board's tray, behind its cells.
  final Color board;

  /// The line around the board's tray.
  final Color boardRim;

  /// An empty cell.
  final Color emptyCell;

  /// The thin line around each cell.
  final Color cellEdge;

  /// Lines' piece colors, in LIN-03's order.
  final List<Color> linesPieces;

  /// Fit's piece colors, by piece number; past the last, they start again.
  final List<Color> fitPieces;

  /// Merge's tile colors, from 2 upward; past the last, they start again.
  final List<Color> mergeTiles;

  /// Buttons, the best score and other highlights.
  final Color accent;

  /// Cards and panels laid on the screen.
  final Color card;

  /// Text on the screen and on cards.
  final Color text;

  /// Secondary text.
  final Color mutedText;

  /// How every board and piece cell is drawn.
  final ICellStyle cellStyle;

  /// [page] laid on the look's [screen] gradient; the page's own
  /// background must be see-through.
  Widget onGround(Widget page) => DecoratedBox(
    decoration: BoxDecoration(gradient: screen),
    child: page,
  );

  /// The pixels [framed] adds across a board, and down it: a screen
  /// sizes its board to the room left once they are taken.
  static const double framing = 2 * (_rim + _room);

  static const double _rim = 1.5;
  static const double _room = 6;

  /// [board] set in its tray: the board's color, a rim and a little room
  /// around the cells, [framing] pixels in all.
  Widget framed(Widget board) => DecoratedBox(
    decoration: BoxDecoration(
      color: this.board,
      border: Border.all(color: boardRim, width: _rim),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Padding(padding: const EdgeInsets.all(_room), child: board),
  );

  /// The Material theme in this look: dark, seeded with [accent], every
  /// text in [displayFont], display text heavier.
  ThemeData materialTheme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: Brightness.dark,
      surface: card,
    );
    final text = ThemeData(
      colorScheme: scheme,
      fontFamily: displayFont,
    ).textTheme;
    TextStyle display(TextStyle? style) =>
        (style ?? const TextStyle()).copyWith(
          fontFamily: displayFont,
          fontVariations: const [FontVariation.weight(600)],
        );
    return ThemeData(
      colorScheme: scheme,
      fontFamily: displayFont,
      scaffoldBackgroundColor: board,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      textTheme: text.copyWith(
        displayLarge: display(text.displayLarge),
        displayMedium: display(text.displayMedium),
        displaySmall: display(text.displaySmall),
        headlineLarge: display(text.headlineLarge),
        headlineMedium: display(text.headlineMedium),
        headlineSmall: display(text.headlineSmall),
        titleLarge: display(text.titleLarge),
        titleMedium: display(text.titleMedium),
      ),
    );
  }
}
