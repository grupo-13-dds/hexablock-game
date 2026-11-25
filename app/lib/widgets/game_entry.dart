import 'package:flutter/material.dart';

/// One playable game on the home screen: a carousel card with its title,
/// and the screen it opens when tapped.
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
  Widget build(BuildContext context) => InkWell(
    onTap: () =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: open)),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          const Icon(Icons.play_circle_fill, size: 48),
        ],
      ),
    ),
  );
}
