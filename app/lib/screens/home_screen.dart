import 'package:flutter/material.dart';

import '../widgets/game_entry.dart';

/// The home screen: the suite's name, settings and the game selector
/// (APP-01).
///
/// It lists the [games] `main` gives it and opens none by itself, so a new
/// game needs a new entry in `main` and no change here. The games still
/// being built show under [comingSoon], greyed out, and settings stays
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
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ...games,
        for (final title in comingSoon)
          Card(
            child: ListTile(
              enabled: false,
              title: Text(title),
              subtitle: const Text('Coming soon'),
            ),
          ),
      ],
    ),
  );
}
