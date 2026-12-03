import 'package:flutter/material.dart';

import '../theme/game_theme.dart';
import 'game_entry.dart';

/// The home screen's big card: the featured game's emblem, its name and
/// one Play button that opens it.
final class FeaturedGameCard extends StatelessWidget {
  /// Creates the card of [game], drawn in [look].
  const FeaturedGameCard({super.key, required this.game, required this.look});

  /// The game the card features.
  final GameEntry game;

  /// The colors and cell style it is drawn in.
  final GameTheme look;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      key: const Key('featured'),
      decoration: BoxDecoration(
        color: look.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: game.color.withValues(alpha: 0.6),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(color: game.color.withValues(alpha: 0.25), blurRadius: 24),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'PLAY NOW',
              style: const TextStyle()
                  .merge(text.labelMedium)
                  .copyWith(color: look.mutedText, letterSpacing: 2),
            ),
            const SizedBox(height: 10),
            game.emblem(120, look.cellStyle),
            const SizedBox(height: 10),
            Text(game.title, style: text.headlineMedium),
            const SizedBox(height: 14),
            FilledButton(
              key: const Key('play'),
              style: FilledButton.styleFrom(
                backgroundColor: look.accent,
                foregroundColor: look.board,
                padding: const EdgeInsets.symmetric(
                  horizontal: 44,
                  vertical: 14,
                ),
                textStyle: text.titleLarge,
              ),
              onPressed: () => game.openFrom(context),
              child: const Text('Play'),
            ),
          ],
        ),
      ),
    );
  }
}
