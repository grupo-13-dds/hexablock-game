import 'package:flutter/material.dart';

import '../l10n/texts.dart';
import '../theme/game_theme.dart';
import 'hex_icon_button.dart';
import '../theme/effects_scope.dart';

/// The heads-up display of a match screen, as the approved design's
/// `Lines`, `Merge` and `Fit` boards draw it under the [MatchTitleBar]: a
/// row of buttons on the left (pause, undo, redo) with a [corner] on the
/// right (the best score, the time, the stars), and the [headline] under
/// them (the score, or Fit's counters).
///
/// Shared by the Lines, Merge and Fit screens; each passes its own buttons
/// and numbers, so the header knows no game.
final class MatchHeader extends StatelessWidget {
  /// Creates the header with [buttons], [corner] and [headline].
  const MatchHeader({
    super.key,
    required this.buttons,
    required this.headline,
    this.corner = const SizedBox.shrink(),
  });

  /// The buttons at the left, such as pause, undo and redo.
  final List<Widget> buttons;

  /// What shows large under the buttons: the score.
  final Widget headline;

  /// What shows at the right of the buttons: the best score, or nothing.
  final Widget corner;

  /// A square button of the design showing [icon], keyed [key], that runs
  /// [onPressed].
  static Widget squareButton({
    required Key key,
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
    required GameTheme look,
  }) => HexIconButton(
    key: key,
    icon: Icon(icon, color: look.text, size: 26),
    tooltip: tooltip,
    look: look,
    onPressed: onPressed,
  );

  /// The best score: a star and [score], in [color], the look's record.
  static Widget best(int score, Color color) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.star_rounded, color: color, size: 22),
      const SizedBox(width: 4),
      Text(
        grouped(score),
        key: const Key('best'),
        style: figures.copyWith(color: color, fontSize: 18),
      ),
    ],
  );

  /// The best score, as [best] draws it, and the playing [time] beside it,
  /// shrunk together on a narrow screen.
  static Widget bestAndTime(int score, Color color, Widget time) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [best(score, color), const SizedBox(width: 14), time],
    ),
  );

  /// [score] large, as the headline, under a "Score" label; when it goes
  /// up, the points gained rise from it as "+N" and fade.
  static Widget score(int score, GameTheme look) =>
      _Score(score: score, look: look);

  /// Numbers in the display font, bold, with every digit the same width,
  /// so a counter does not shake as it changes.
  static const TextStyle figures = TextStyle(
    fontFamily: GameTheme.displayFont,
    fontVariations: [FontVariation.weight(700)],
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// A small label over a number, such as "SCORE" or "MOVES", in [color].
  static TextStyle label(Color color) => TextStyle(
    fontFamily: GameTheme.bodyFont,
    fontVariations: const [FontVariation.weight(800)],
    fontSize: 11,
    letterSpacing: 1.3,
    color: color,
  );

  /// [value] with a comma between each group of three digits: "1,240".
  static String grouped(int value) {
    final digits = value.abs().toString();
    final groups = <String>[];
    for (var end = digits.length; end > 0; end -= 3) {
      groups.insert(0, digits.substring(end - 3 < 0 ? 0 : end - 3, end));
    }
    return '${value < 0 ? '-' : ''}${groups.join(',')}';
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            for (final button in buttons)
              Padding(padding: const EdgeInsets.only(right: 10), child: button),
            // The corner takes the room the buttons leave and keeps to its
            // right edge, so it stays put whatever buttons show.
            Expanded(
              child: Align(alignment: Alignment.centerRight, child: corner),
            ),
          ],
        ),
        headline,
      ],
    ),
  );
}

/// The score, with the points just gained rising from it.
final class _Score extends StatefulWidget {
  const _Score({required this.score, required this.look});

  final int score;
  final GameTheme look;

  @override
  State<_Score> createState() => _ScoreState();
}

final class _ScoreState extends State<_Score>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rise = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  /// The points the last rise shows.
  int _gain = 0;

  @override
  void didUpdateWidget(_Score oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.score > oldWidget.score &&
        !MediaQuery.disableAnimationsOf(context)) {
      _gain = widget.score - oldWidget.score;
      _rise.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _rise.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = widget.look;
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            Texts.of(context).scoreLabel,
            style: MatchHeader.label(look.mutedText),
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              // Its own layer: a glowing text is blurred again whenever its
              // layer is redrawn, and the clock beside it ticks every second.
              RepaintBoundary(
                child: Text(
                  MatchHeader.grouped(widget.score),
                  key: const Key('score'),
                  style: MatchHeader.figures.copyWith(
                    fontSize: 44,
                    height: 1.1,
                    color: Colors.white,
                    shadows: EffectsScope.glows(context, [
                      Shadow(
                        color: look.scoreGlow.withValues(alpha: 0.4),
                        blurRadius: 14,
                      ),
                    ]),
                  ),
                ),
              ),
              // A Positioned must be the Stack's own child, so the rise
              // animates inside it.
              Positioned(
                right: -64,
                top: 6,
                child: AnimatedBuilder(
                  animation: _rise,
                  builder: (context, _) => _rise.isAnimating
                      ? Transform.translate(
                          offset: Offset(0, -28 * _rise.value),
                          child: Opacity(
                            opacity: 1 - _rise.value,
                            child: Text(
                              '+${MatchHeader.grouped(_gain)}',
                              style: MatchHeader.figures.copyWith(
                                fontSize: 22,
                                color: look.accent,
                              ),
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
