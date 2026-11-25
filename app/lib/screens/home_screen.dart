import 'package:flutter/material.dart';

import '../widgets/game_entry.dart';

/// The home screen: the suite's name, settings and the game selector
/// (APP-01).
///
/// It shows the [games] `main` gives it as cards in a carousel that snaps
/// from one card to the next, and opens none by itself, so a new game
/// needs a new entry in `main` and no change here. The games still being
/// built follow as greyed-out [comingSoon] cards, and settings stays
/// disabled until there is a setting to change.
final class HomeScreen extends StatelessWidget {
  /// Creates the menu of [games], with [comingSoon] listed but disabled.
  const HomeScreen({
    super.key,
    required this.games,
    this.comingSoon = const [],
  });

  /// The games that can be played, in menu order.
  final List<GameEntry> games;

  /// The titles of the games not playable yet.
  final List<String> comingSoon;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('HexaBlock Suite'),
      actions: const [
        IconButton(
          key: Key('settings'),
          icon: Icon(Icons.settings),
          tooltip: 'Settings',
          onPressed: null,
        ),
      ],
    ),
    body: Center(
      child: SizedBox(
        height: 320,
        child: CarouselView(
          itemExtent: 280,
          shrinkExtent: 160,
          itemSnapping: true,
          // Each card handles its own tap, so a game opens the screen its
          // entry was built with and a coming-soon card does nothing.
          enableSplash: false,
          padding: const EdgeInsets.all(8),
          children: [
            ...games,
            for (final title in comingSoon) _comingSoonCard(context, title),
          ],
        ),
      ),
    ),
  );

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
