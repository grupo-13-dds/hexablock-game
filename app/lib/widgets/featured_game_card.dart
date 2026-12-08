import 'package:flutter/material.dart';

import '../theme/game_theme.dart';
import 'game_entry.dart';
import 'neon_panel.dart';
import 'pill_button.dart';

/// The home screen's big card: the featured game's name, a preview of its
/// board and one Play button that opens it.
///
/// Its rim and glow take the game's color. When another game is featured,
/// the new content slides in from the side of the change ([fromRight]), as
/// the design's motion asks, while the rim's color fades to the new one.
final class FeaturedGameCard extends StatelessWidget {
  /// Creates the card of [game], drawn in [look], its content sliding in
  /// from the right when [fromRight], from the left otherwise.
  const FeaturedGameCard({
    super.key,
    required this.game,
    required this.look,
    this.fromRight = true,
  });

  /// The game the card features.
  final GameEntry game;

  /// The colors and cell style it is drawn in.
  final GameTheme look;

  /// Whether the content slides in from the right.
  final bool fromRight;

  /// How far, in pixels, new content starts from its place.
  static const double _slide = 28;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return NeonPanel(
      key: const Key('featured'),
      look: look,
      rim: game.color.withValues(alpha: 0.67),
      radius: 30,
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 22),
      child: AnimatedSwitcher(
        duration: still ? Duration.zero : const Duration(milliseconds: 380),
        switchInCurve: const Cubic(0.1, 0.9, 0.25, 1),
        layoutBuilder: (current, previous) =>
            current ?? const SizedBox.shrink(),
        transitionBuilder: (child, animation) => AnimatedBuilder(
          animation: animation,
          child: child,
          builder: (context, child) => Opacity(
            opacity: 0.15 + 0.85 * animation.value,
            child: Transform.translate(
              offset: Offset(
                (fromRight ? _slide : -_slide) * (1 - animation.value),
                0,
              ),
              child: child,
            ),
          ),
        ),
        child: _Content(key: ValueKey(game.id), game: game, look: look),
      ),
    );
  }
}

/// What the card shows of one game.
final class _Content extends StatelessWidget {
  const _Content({super.key, required this.game, required this.look});

  final GameEntry game;
  final GameTheme look;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          game.title,
          key: const Key('featured-title'),
          style: TextStyle(
            fontFamily: GameTheme.displayFont,
            fontVariations: const [FontVariation.weight(700)],
            fontSize: 40,
            height: 1.1,
            color: look.text,
          ),
        ),
      ),
      Expanded(
        child: Center(
          child: LayoutBuilder(
            builder: (context, constraints) => game.previewIn(
              constraints.biggest.shortestSide.clamp(0, 300).toDouble(),
              look,
            ),
          ),
        ),
      ),
      PillButton(
        key: const Key('play'),
        label: 'Play',
        look: look,
        onPressed: () => game.openFrom(context),
      ),
    ],
  );
}
