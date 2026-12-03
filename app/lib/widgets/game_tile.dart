import 'package:flutter/material.dart';

import '../theme/game_theme.dart';

/// A small square on the home screen: a game's emblem and name.
///
/// Tapping a playable game's tile makes it the featured one; a game still
/// being built shows greyed with "Coming soon", and its tap does nothing.
final class GameTile extends StatelessWidget {
  /// Creates the tile titled [title] with [emblem], drawn in [look], that
  /// runs [onTap]; [playable] is false for a game still being built.
  const GameTile({
    super.key,
    required this.title,
    required this.emblem,
    required this.look,
    required this.onTap,
    this.playable = true,
  });

  /// The game's name.
  final String title;

  /// The game's emblem.
  final Widget emblem;

  /// The colors it is drawn in.
  final GameTheme look;

  /// What a tap does: features the game.
  final VoidCallback onTap;

  /// Whether the game can be played yet.
  final bool playable;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Opacity(
      opacity: playable ? 1 : 0.45,
      child: Material(
        color: look.card,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: playable ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                emblem,
                const SizedBox(height: 6),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall,
                ),
                Text(
                  playable ? 'Tap to feature' : 'Coming soon',
                  style: const TextStyle()
                      .merge(text.labelSmall)
                      .copyWith(color: look.mutedText),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
