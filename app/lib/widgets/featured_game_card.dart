import 'package:adapters/presenters/home/featured_card_view.dart';
import 'package:adapters/presenters/home/featured_stat_view.dart';
import 'package:flutter/material.dart';

import '../l10n/texts.dart';
import '../theme/game_theme.dart';
import 'cell_image_cache.dart';
import 'game_entry.dart';
import 'neon_panel.dart';
import 'pill_button.dart';
import 'skeleton.dart';

/// The home screen's big card: the featured game's name, a preview of its
/// board and one Play button that calls [onPlay].
///
/// Its rim and glow take the game's color. When another game is featured,
/// the new content slides in from the side of the change ([fromRight]), as
/// the design's motion asks, while the rim's color fades to the new one.
final class FeaturedGameCard extends StatelessWidget {
  /// Creates the card of [game], drawn in [look], that calls [onPlay] when
  /// Play is pressed, its content sliding in from the right when
  /// [fromRight], from the left otherwise.
  const FeaturedGameCard({
    super.key,
    required this.game,
    required this.look,
    required this.images,
    required this.onPlay,
    this.card = const FeaturedCardView.loading(),
    this.fromRight = true,
  });

  /// The game the card features.
  final GameEntry game;

  /// The colors and cell style it is drawn in.
  final GameTheme look;

  /// The images the preview's cells are copied from.
  final CellImageCache images;

  /// What Play does: the home screen opens the game and reads its card
  /// again when the player comes back.
  final VoidCallback onPlay;

  /// Whether the content slides in from the right.
  final bool fromRight;

  /// What the card says of its game: a status line over the name and stat
  /// boxes beside the preview, skeleton blocks while they are read.
  final FeaturedCardView card;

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
        child: _Content(
          key: ValueKey(game.id),
          game: game,
          look: look,
          images: images,
          card: card,
          onPlay: onPlay,
        ),
      ),
    );
  }
}

/// What the card shows of one game.
final class _Content extends StatelessWidget {
  const _Content({
    super.key,
    required this.game,
    required this.look,
    required this.images,
    required this.card,
    required this.onPlay,
  });

  final GameEntry game;
  final GameTheme look;
  final CellImageCache images;
  final FeaturedCardView card;
  final VoidCallback onPlay;

  /// How wide the column of stat boxes beside the preview is.
  static const double _statsWidth = 96;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          card.status.toUpperCase(),
          key: const Key('featured-status'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: GameTheme.bodyFont,
            fontVariations: const [FontVariation.weight(800)],
            fontSize: 13.5,
            letterSpacing: 1.6,
            color: game.color,
          ),
        ),
      ),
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
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Center(
                  child: LayoutBuilder(
                    builder: (context, constraints) => game.previewIn(
                      constraints.biggest.shortestSide.clamp(0, 300).toDouble(),
                      look,
                      images,
                    ),
                  ),
                ),
              ),
              if (!card.loaded || card.stats.isNotEmpty) ...[
                const SizedBox(width: 10),
                // A short card scales its stats down rather than clip them.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: _statsWidth,
                    child: Skeleton(
                      effects: look.effects,
                      loading: !card.loaded,
                      shape: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < 2; i++)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: _StatBox(
                                look: look,
                                label: Skeleton.block(
                                  look.skeleton,
                                  height: 11,
                                  width: 52,
                                ),
                                value: Skeleton.block(
                                  look.skeleton,
                                  height: 18,
                                  width: 60,
                                ),
                              ),
                            ),
                        ],
                      ),
                      child: Column(
                        key: const Key('featured-stats'),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final stat in card.stats)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: _statBox(stat),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      PillButton(
        key: const Key('play'),
        label: Texts.of(context).play,
        look: look,
        onPressed: onPlay,
      ),
    ],
  );

  /// The box of [stat]: its label over its value, the value in the
  /// record's color when it is a best result.
  Widget _statBox(FeaturedStatView stat) => _StatBox(
    look: look,
    label: Text(
      stat.label.toUpperCase(),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: GameTheme.bodyFont,
        fontVariations: const [FontVariation.weight(800)],
        fontSize: 11.5,
        letterSpacing: 0.9,
        color: look.mutedText,
      ),
    ),
    value: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        stat.value,
        maxLines: 1,
        style: TextStyle(
          fontFamily: GameTheme.displayFont,
          fontVariations: const [FontVariation.weight(700)],
          fontFeatures: const [FontFeature.tabularFigures()],
          fontSize: 22,
          color: stat.record ? look.record : look.text,
        ),
      ),
    ),
  );
}

/// A dark stat box of the featured card, as the `Menu` board draws it: a
/// [label] over a [value].
final class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.look,
    required this.label,
    required this.value,
  });

  final GameTheme look;
  final Widget label;
  final Widget value;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
    decoration: BoxDecoration(
      color: look.board,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: look.cellEdge),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [label, const SizedBox(height: 4), value],
    ),
  );
}
