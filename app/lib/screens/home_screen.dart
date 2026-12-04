import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../widgets/game_entry.dart';

/// The home screen: the suite's name, settings and the game selector
/// (APP-01).
///
/// It shows the [games] `main` gives it as cards in a carousel that snaps
/// from one card to the next, with the next card peeking in, and opens
/// none by itself, so a new game needs a new entry in `main` and no change
/// here. The games still being built follow as grey [comingSoon] cards,
/// and the cogwheel opens the [settings] pop-up (APP-10). The
/// [actions] `main` gives it (the leaderboard and account buttons) come before
/// settings.
final class HomeScreen extends StatelessWidget {
  /// Creates the menu of [games], with [comingSoon] listed but disabled,
  /// [actions] in the app bar and the cogwheel opening [settings].
  const HomeScreen({
    super.key,
    required this.games,
    required this.settings,
    this.comingSoon = const [],
    this.actions = const [],
  });

  /// The games that can be played, in menu order.
  final List<GameEntry> games;

  /// The titles of the games not playable yet.
  final List<String> comingSoon;

  /// The app bar's buttons before settings, already wired by `main`.
  final List<Widget> actions;

  /// Builds the settings pop-up the cogwheel opens, wired by `main`.
  final WidgetBuilder settings;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('HexaBlock Suite'),
      actions: [
        ...actions,
        IconButton(
          key: const Key('settings'),
          icon: const Icon(Icons.settings),
          tooltip: 'Settings',
          onPressed: () =>
              showDialog<void>(context: context, builder: settings),
        ),
      ],
    ),
    body: LayoutBuilder(
      builder: (context, constraints) {
        // A card takes three quarters of the screen, so the next one peeks
        // in beside it.
        final cardWidth = math.min(constraints.maxWidth * 0.75, 320.0);
        final faceWidth = cardWidth - 2 * _gap;
        return Center(
          child: SizedBox(
            height: 360,
            child: CarouselView(
              itemExtent: cardWidth,
              shrinkExtent: cardWidth / 2,
              itemSnapping: true,
              // Each card handles its own tap, so a game opens the screen
              // its entry was built with and a coming-soon card does
              // nothing.
              enableSplash: false,
              // The default card color is the page's own, which hid the
              // cards; a container color and a shadow set them apart.
              backgroundColor: Theme.of(
                context,
              ).colorScheme.surfaceContainerHighest,
              elevation: 3,
              padding: const EdgeInsets.symmetric(
                horizontal: _gap,
                vertical: 12,
              ),
              children: [
                for (final game in games) _fixedFace(faceWidth, game),
                for (final title in comingSoon)
                  _fixedFace(faceWidth, _comingSoonCard(context, title)),
              ],
            ),
          ),
        );
      },
    ),
  );

  /// The space on each side of a card.
  static const double _gap = 8;

  /// Lays [face] out at the card's full width, so a card narrowing at the
  /// carousel's edge hides part of its face instead of squeezing its text.
  Widget _fixedFace(double width, Widget face) =>
      OverflowBox(minWidth: width, maxWidth: width, child: face);

  /// The greyed-out card of a game not playable yet; it has no tap.
  Widget _comingSoonCard(BuildContext context, String title) {
    final theme = Theme.of(context);
    return DefaultTextStyle.merge(
      style: TextStyle(color: theme.disabledColor),
      textAlign: TextAlign.center,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.hexagon_outlined, size: 72, color: theme.disabledColor),
            const SizedBox(height: 16),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              // The headline style carries its own color, so the grey is
              // set again on top of it.
              style: const TextStyle()
                  .merge(theme.textTheme.headlineSmall)
                  .copyWith(color: theme.disabledColor),
            ),
            const SizedBox(height: 16),
            const Text('Coming soon'),
          ],
        ),
      ),
    );
  }
}
