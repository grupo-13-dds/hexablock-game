import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'widgets/game_entry.dart';

/// The HexaBlock Suite app. It opens on the home screen, whose games and
/// app-bar buttons `main` wired.
final class HexaBlockApp extends StatelessWidget {
  /// Creates the app with the [games] it can play, the [comingSoon] titles
  /// of those still being built and the home screen's [homeActions].
  const HexaBlockApp({
    super.key,
    required this.games,
    this.comingSoon = const [],
    this.homeActions = const [],
  });

  /// The games that can be played, in menu order.
  final List<GameEntry> games;

  /// The titles of the games not playable yet.
  final List<String> comingSoon;

  /// The home screen's app-bar buttons before settings (the account
  /// button).
  final List<Widget> homeActions;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'HexaBlock Suite',
    theme: ThemeData(colorSchemeSeed: Colors.teal),
    home: HomeScreen(
      games: games,
      comingSoon: comingSoon,
      actions: homeActions,
    ),
  );
}
