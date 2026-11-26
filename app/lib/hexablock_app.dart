import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'widgets/game_entry.dart';

/// The HexaBlock Suite app. It opens on the home screen, whose games `main`
/// wired.
final class HexaBlockApp extends StatelessWidget {
  /// Creates the app with the [games] it can play and the [comingSoon]
  /// titles of those still being built.
  const HexaBlockApp({
    super.key,
    required this.games,
    this.comingSoon = const [],
  });

  /// The games that can be played, in menu order.
  final List<GameEntry> games;

  /// The titles of the games not playable yet.
  final List<String> comingSoon;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'HexaBlock Suite',
    theme: ThemeData(colorSchemeSeed: Colors.teal),
    home: HomeScreen(games: games, comingSoon: comingSoon),
  );
}
