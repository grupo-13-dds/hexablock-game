import 'package:flutter/material.dart';

import '../l10n/texts.dart';
import '../theme/effects_scope.dart';
import '../theme/game_theme.dart';

/// The top row of a match screen, as the approved design draws it: a back
/// arrow, the game's [title] in the display font with a soft mint glow,
/// and [end] at the far right, such as Fit's level.
///
/// Shared by the Lines, Merge and Fit screens in place of an app bar, so
/// the screen's neon ground shows behind it. It stays above the pop-ups
/// that cover the match, so the player can always leave.
final class MatchTitleBar extends StatelessWidget {
  /// Creates the bar titled [title] in [look], whose back arrow runs
  /// [onBack], with [end] at the far right.
  const MatchTitleBar({
    super.key,
    required this.look,
    required this.title,
    required this.onBack,
    this.end = const SizedBox.shrink(),
  });

  /// The colors it is drawn in.
  final GameTheme look;

  /// The game's name.
  final String title;

  /// What the back arrow does: leave the game.
  final VoidCallback onBack;

  /// What shows at the far right, or nothing.
  final Widget end;

  /// [text] at the bar's far right, in [color], as Fit's level in the
  /// look's magenta.
  static Widget tag(String text, Color color) => Builder(
    builder: (context) => Text(
      text,
      key: const Key('title-tag'),
      style: _display(context, color, 15),
    ),
  );

  /// The title's style: the display font, white, glowing in [glow] while
  /// the visual effects of [context] are on.
  static TextStyle _display(BuildContext context, Color glow, double size) =>
      TextStyle(
        fontFamily: GameTheme.displayFont,
        fontVariations: const [FontVariation.weight(700)],
        fontSize: size,
        color: Colors.white,
        shadows: EffectsScope.glows(context, [
          Shadow(color: glow.withValues(alpha: 0.32), blurRadius: 12),
        ]),
      );

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 4, 16, 4),
    child: Row(
      children: [
        IconButton(
          key: const Key('back'),
          icon: Icon(Icons.arrow_back_rounded, color: look.text),
          iconSize: 26,
          tooltip: Texts.of(context).back,
          onPressed: onBack,
        ),
        const SizedBox(width: 4),
        Expanded(
          // Its own layer: a glowing text is blurred again whenever its
          // layer is redrawn, and the clock below ticks every second.
          child: RepaintBoundary(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _display(context, look.accent, 22),
            ),
          ),
        ),
        end,
      ],
    ),
  );
}
