import 'package:flutter/material.dart';

import '../l10n/texts.dart';
import '../theme/game_theme.dart';
import 'neon_floor.dart';
import '../theme/effects_scope.dart';

/// The frame of a screen opened from the home screen that is not a match,
/// as the approved design's `Cuenta` and `Ranking` boards draw it: the
/// look's neon ground with a faint [NeonFloor], a back arrow, the [title]
/// in the display font with a soft mint glow, a [subtitle] under it, [end]
/// at the far right, and the screen's [body] below.
///
/// It knows no screen: each passes its title and its content. The back
/// arrow leaves the screen.
final class PageScaffold extends StatelessWidget {
  /// Creates the frame titled [title] around [body], in [look].
  const PageScaffold({
    super.key,
    required this.look,
    required this.title,
    required this.body,
    this.subtitle = '',
    this.end = const SizedBox.shrink(),
  });

  /// The colors it is drawn in.
  final GameTheme look;

  /// The screen's name.
  final String title;

  /// A line under the title; nothing shows when it is empty.
  final String subtitle;

  /// What shows at the title's far right, or nothing.
  final Widget end;

  /// The screen's content.
  final Widget body;

  @override
  Widget build(BuildContext context) => look.onGround(
    Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: NeonFloor(look: look, opacity: 0.22),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(context),
                  const SizedBox(height: 16),
                  Expanded(child: body),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _header(BuildContext context) => Row(
    children: [
      IconButton(
        key: const Key('back'),
        icon: Icon(Icons.arrow_back_rounded, color: look.text),
        iconSize: 26,
        tooltip: Texts.of(context).back,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      const SizedBox(width: 6),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: GameTheme.displayFont,
                fontVariations: const [FontVariation.weight(700)],
                fontSize: 26,
                height: 1.1,
                color: Colors.white,
                shadows: EffectsScope.glows(context, [
                  Shadow(
                    color: look.accent.withValues(alpha: 0.32),
                    blurRadius: 12,
                  ),
                ]),
              ),
            ),
            if (subtitle.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  subtitle,
                  key: const Key('subtitle'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: look.mutedText),
                ),
              ),
          ],
        ),
      ),
      end,
    ],
  );
}
