import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../widgets/effects_cell_style.dart';
import 'effects_scope.dart';
import '../widgets/i_cell_style.dart';
import '../widgets/neon_cell_style.dart';

/// Every color the app's screens draw with, in one look.
///
/// Built once in `main`, which gives it to every screen and to the app's
/// Material theme ([materialTheme]), so no screen keeps colors of its own;
/// a screen built on its own, as in a test, draws in [neonArcade]. Each
/// game's pieces keep their own list, in the order its rules name them:
/// Lines' six colors follow LIN-03 (red, orange, yellow, green, blue,
/// purple). [neonArcade] is the look the team chose on 2026-12-02: a violet
/// arcade glow, glass hexagons with lit outlines and mint accents, inspired
/// by casual block-puzzle games and credited on the settings screen. Since
/// 2026-12-08 it follows the approved neon 2.5D design (`hexa-ui-reference`
/// skill): its colors come from the design's `Main` board, and its cells
/// have volume. The decorative [effects] (every colored glow, the moving
/// floor and the decorative loops) follow the player's setting;
/// [neonArcade] keeps them on, and `main` gives the setting with
/// [withEffects].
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
    required this.magenta,
    required this.record,
    required this.panelTop,
    required this.panelBottom,
    required this.buttonRim,
    required this.pressShadow,
    required this.floorLine,
    required this.scoreGlow,
    required this.streak,
    required this.danger,
    required this.skeleton,
    required this.medals,
    required this.avatars,
    required this.handSkin,
    required this.handOutline,
    required this.handCrease,
    required this.handNail,
    required this.iconGround,
    required this.richCell,
    required this.plainCell,
    required this.effects,
  });

  /// The Neon Arcade board's color, also the ground of its glass cells.
  static const Color _night = Color(0xFF0E0721);

  /// The Neon Arcade look.
  static const GameTheme neonArcade = GameTheme(
    screen: RadialGradient(
      center: Alignment.topCenter,
      radius: 1.4,
      colors: [Color(0xFF3A1A6E), Color(0xFF170B33), Color(0xFF0B0618)],
      stops: [0, 0.55, 1],
    ),
    board: _night,
    boardRim: Color(0xFF5B3AA8),
    emptyCell: Color(0xFF4A3E72),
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
    magenta: Color(0xFFFF3D9A),
    record: Color(0xFFFFE83D),
    panelTop: Color(0xEB241347),
    panelBottom: Color(0xF0100826),
    buttonRim: Color(0xFF7B5BE0),
    pressShadow: Color(0xFF0E8A6E),
    floorLine: Color(0x52FF3D9A),
    scoreGlow: Color(0xFFC46BFF),
    streak: Color(0xFFFF9A3D),
    danger: Color(0xFFFF3D6E),
    skeleton: Color(0xFF3A2D68),
    medals: [Color(0xFFFFC23D), Color(0xFFC9C3E6), Color(0xFFE0844A)],
    avatars: [
      Color(0xFFFF3D9A),
      Color(0xFF3DD2FF),
      Color(0xFFFF9A3D),
      Color(0xFF9DFF3D),
      Color(0xFFC46BFF),
      Color(0xFFFFE83D),
      Color(0xFF3DFFD0),
    ],
    handSkin: Color(0xFFF6C9A2),
    handOutline: Color(0xFF6B3E22),
    handCrease: Color(0xFFE2A37A),
    handNail: Color(0xFFFCE4D2),
    iconGround: RadialGradient(
      center: Alignment.topCenter,
      radius: 1.1,
      colors: [Color(0xFF4A2290), Color(0xFF1E0E45), Color(0xFF0B0618)],
      stops: [0, 0.55, 1],
    ),
    richCell: NeonCellStyle(ground: _night, blurredGlow: true),
    plainCell: NeonCellStyle(ground: _night, blurredGlow: false),
    effects: _effectsOn,
  );

  /// The effects of a look built without the player's setting: always on.
  static const ValueListenable<bool> _effectsOn = _EffectsOn();

  /// The app's font, set heavier for display text: titles, scores, game
  /// names and tile numbers.
  static const String displayFont = 'Fredoka';

  /// The font of body text and labels.
  static const String bodyFont = 'Nunito';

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

  /// The second neon, beside [accent]: the floor's grid and the suite's
  /// name.
  final Color magenta;

  /// A best score or record.
  final Color record;

  /// The top of a panel's gradient.
  final Color panelTop;

  /// The bottom of a panel's gradient.
  final Color panelBottom;

  /// The rim of a secondary (violet) button.
  final Color buttonRim;

  /// The edge under the primary (mint) button, its 3D side.
  final Color pressShadow;

  /// The lines of the floor's grid.
  final Color floorLine;

  /// The soft glow around a match's score.
  final Color scoreGlow;

  /// The rim and flame of Lines' streak badge (LIN-08).
  final Color streak;

  /// A lost match: the rim and glow of the defeat pop-up's panel.
  final Color danger;

  /// A skeleton block: the grey-violet shape that stands in for content
  /// still coming from the server.
  final Color skeleton;

  /// The leaderboard's podium, from the first place down: gold, silver
  /// and bronze.
  final List<Color> medals;

  /// The players' avatars on the leaderboard, by position; past the last,
  /// they start again.
  final List<Color> avatars;

  /// The skin of the gesture help's pointing hand.
  final Color handSkin;

  /// The dark line around the pointing hand.
  final Color handOutline;

  /// The crease of the pointing hand's palm.
  final Color handCrease;

  /// The nail of the pointing hand's finger.
  final Color handNail;

  /// The ground of the app's launcher icon: a deeper violet than [screen],
  /// as the design's `Icono` board paints it.
  final Gradient iconGround;

  /// How a cell is drawn while the visual effects are on.
  final ICellStyle richCell;

  /// How a cell is drawn while the visual effects are off.
  final ICellStyle plainCell;

  /// Whether the decorative visual effects are on: the blurred glow of the
  /// cells, of the texts and of the boxes, the moving floor and the
  /// decorative loops. Dark shadows that keep a text readable stay.
  final ValueListenable<bool> effects;

  /// How every board and piece cell is drawn: [richCell] or [plainCell],
  /// as [effects] says at each paint.
  ICellStyle get cellStyle =>
      EffectsCellStyle(effects: effects, rich: richCell, plain: plainCell);

  /// This look with its decorative effects following [effects], the
  /// player's setting.
  GameTheme withEffects(ValueListenable<bool> effects) => GameTheme(
    screen: screen,
    board: board,
    boardRim: boardRim,
    emptyCell: emptyCell,
    cellEdge: cellEdge,
    linesPieces: linesPieces,
    fitPieces: fitPieces,
    mergeTiles: mergeTiles,
    accent: accent,
    card: card,
    text: text,
    mutedText: mutedText,
    magenta: magenta,
    record: record,
    panelTop: panelTop,
    panelBottom: panelBottom,
    buttonRim: buttonRim,
    pressShadow: pressShadow,
    floorLine: floorLine,
    scoreGlow: scoreGlow,
    streak: streak,
    danger: danger,
    skeleton: skeleton,
    medals: medals,
    avatars: avatars,
    handSkin: handSkin,
    handOutline: handOutline,
    handCrease: handCrease,
    handNail: handNail,
    iconGround: iconGround,
    richCell: richCell,
    plainCell: plainCell,
    effects: effects,
  );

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

  /// [board] set in its tray: the board's color, a rim with a soft violet
  /// glow, as the design's board frame, and a little room around the cells,
  /// [framing] pixels in all. The glow's blur shows only while the visual
  /// effects are on.
  Widget framed(Widget board) => Builder(
    builder: (context) => DecoratedBox(
      decoration: BoxDecoration(
        color: this.board,
        border: Border.all(color: boardRim, width: _rim),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: boardRim.withValues(alpha: 0.08), spreadRadius: 4),
          ...EffectsScope.glows(context, [
            BoxShadow(color: buttonRim.withValues(alpha: 0.16), blurRadius: 16),
          ]),
        ],
      ),
      child: Padding(padding: const EdgeInsets.all(_room), child: board),
    ),
  );

  /// A tray [piece] in its slot: a dark rounded box in the board's color,
  /// as the design's trays hold each piece.
  Widget inSlot(Widget piece) => DecoratedBox(
    decoration: BoxDecoration(
      color: board,
      borderRadius: BorderRadius.circular(16),
    ),
    child: piece,
  );

  /// The Material theme in this look: dark, seeded with [accent], body
  /// text in [bodyFont], titles, scores and buttons in a heavier
  /// [displayFont].
  ThemeData materialTheme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: Brightness.dark,
      surface: card,
    );
    final text = ThemeData(colorScheme: scheme, fontFamily: bodyFont).textTheme;
    const heavy = TextStyle(
      fontFamily: displayFont,
      fontVariations: [FontVariation.weight(600)],
    );
    return ThemeData(
      colorScheme: scheme,
      fontFamily: bodyFont,
      scaffoldBackgroundColor: board,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      textTheme: text.merge(
        const TextTheme(
          displayLarge: heavy,
          displayMedium: heavy,
          displaySmall: heavy,
          headlineLarge: heavy,
          headlineMedium: heavy,
          headlineSmall: heavy,
          titleLarge: heavy,
          titleMedium: heavy,
          labelLarge: heavy,
        ),
      ),
    );
  }
}

/// Visual effects that are always on and never change.
final class _EffectsOn implements ValueListenable<bool> {
  const _EffectsOn();

  @override
  bool get value => true;

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}
