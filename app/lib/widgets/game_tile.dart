import 'package:flutter/material.dart';

import '../theme/game_theme.dart';

/// One game in the home screen's picker: its emblem and its name.
///
/// Every game keeps its tile and its place. Tapping a game's tile makes it
/// the featured one; a game still being built shows faded with a lock, and
/// its tap does nothing.
final class GameTile extends StatelessWidget {
  /// Creates the tile titled [title] with [emblem], drawn in [look], that
  /// runs [onTap]; a [locked] tile is faded and not tapped.
  const GameTile({
    super.key,
    required this.title,
    required this.emblem,
    required this.look,
    required this.onTap,
    this.locked = false,
  });

  /// The game's name.
  final String title;

  /// The game's emblem.
  final Widget emblem;

  /// The colors it is drawn in.
  final GameTheme look;

  /// What a tap does: features the game.
  final VoidCallback onTap;

  /// Whether the game is still being built.
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final color = locked ? look.mutedText : look.text;
    return Semantics(
      button: !locked,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: locked ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 11),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Opacity(opacity: locked ? 0.5 : 1, child: emblem),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: GameTheme.displayFont,
                        fontVariations: const [FontVariation.weight(600)],
                        fontSize: 16,
                        color: color,
                      ),
                    ),
                  ),
                  if (locked) ...[
                    const SizedBox(width: 4),
                    Icon(Icons.lock, size: 12, color: color),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
