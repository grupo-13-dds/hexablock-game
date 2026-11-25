import 'package:flutter/material.dart';

/// One playable game on the home screen: a tinted carousel card with a
/// hexagon, its title and a play button, and the screen it opens when
/// tapped.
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    // Ink paints the face on the card's Material, so the tap's ripple
    // still shows above it.
    return Ink(
      color: colors.primaryContainer,
      child: InkWell(
        onTap: () =>
            Navigator.of(context).push(MaterialPageRoute<void>(builder: open)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.hexagon_outlined,
                size: 72,
                color: colors.onPrimaryContainer,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                // The headline style carries its own color, so the face's
                // text color is set on top of it.
                style: const TextStyle()
                    .merge(theme.textTheme.headlineSmall)
                    .copyWith(color: colors.onPrimaryContainer),
              ),
              const SizedBox(height: 16),
              Icon(Icons.play_circle_fill, size: 48, color: colors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
