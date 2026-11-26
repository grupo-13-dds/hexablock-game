import 'package:flutter/material.dart';

/// One playable game on the home screen: its title, and the screen it opens
/// when tapped.
///
/// `main` builds one per game, with that game's screen already wired, so
/// the home screen lists games without knowing any of them (AGENTS.md,
/// rule 2).
final class GameEntry extends StatelessWidget {
  /// Creates the entry titled [title] that opens what [open] builds.
  const GameEntry({super.key, required this.title, required this.open});

  /// The game's name, as the menu shows it.
  final String title;

  /// Builds the game's screen.
  final WidgetBuilder open;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      title: Text(title),
      trailing: const Icon(Icons.play_arrow),
      onTap: () =>
          Navigator.of(context).push(MaterialPageRoute<void>(builder: open)),
    ),
  );
}
