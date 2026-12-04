import 'package:flutter/material.dart';

import '../theme/game_theme.dart';

/// A small square on the home screen: a game's emblem and name.
///
/// Every game keeps its tile and its place. Tapping a game's tile makes it
/// the featured one; the featured game's tile and a game still being built
/// show greyed, with [note] saying why, and their tap does nothing.
final class GameTile extends StatelessWidget {
  /// Creates the tile titled [title] with [emblem] and [note], drawn in
  /// [look], that runs [onTap]; a [dimmed] tile is greyed and not tapped.
  const GameTile({
    super.key,
    required this.title,
    required this.emblem,
    required this.look,
    required this.onTap,
    this.note = 'Tap to feature',
    this.dimmed = false,
  });

  /// The game's name.
  final String title;

  /// The game's emblem.
  final Widget emblem;

  /// The colors it is drawn in.
  final GameTheme look;

  /// What a tap does: features the game.
  final VoidCallback onTap;

  /// The line under the name: why the tile is greyed, or what a tap does.
  final String note;

  /// Whether the tile is greyed: the featured game, or one still being
  /// built.
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Opacity(
      opacity: dimmed ? 0.45 : 1,
      child: Material(
        color: look.card,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: dimmed ? null : onTap,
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
                  note,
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
