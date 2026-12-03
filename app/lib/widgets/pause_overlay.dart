import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/game_theme.dart';

/// What a paused match shows over its board: the board blurred behind a
/// card with "Paused", a big Resume button, then Restart and Back to menu.
///
/// Layout B of the pause screen, chosen by the team, drawn as a card in the
/// look. Shared by every match screen, which passes what each choice does.
/// Back to the menu leaves the match paused and kept, as the system's back
/// does.
final class PauseOverlay extends StatelessWidget {
  /// Creates the overlay in [look]; [onResume], [onRestart] and [onMenu]
  /// run when the player picks each choice.
  const PauseOverlay({
    super.key,
    required this.onResume,
    required this.onRestart,
    required this.onMenu,
    this.look = GameTheme.neonArcade,
  });

  /// Plays on from where the match was paused.
  final VoidCallback onResume;

  /// Deals a new match, or starts the level again.
  final VoidCallback onRestart;

  /// Leaves the screen; the match stays paused and kept.
  final VoidCallback onMenu;

  /// The colors it is drawn in.
  final GameTheme look;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return BackdropFilter(
      key: const Key('pause-overlay'),
      filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
      child: ColoredBox(
        color: look.board.withValues(alpha: 0.55),
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: look.card,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: look.boardRim, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: look.accent.withValues(alpha: 0.2),
                  blurRadius: 30,
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(36, 28, 36, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Paused', style: text.headlineMedium),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    key: const Key('resume'),
                    onPressed: onResume,
                    style: FilledButton.styleFrom(
                      backgroundColor: look.accent,
                      foregroundColor: look.board,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 36,
                        vertical: 16,
                      ),
                      textStyle: text.titleLarge,
                    ),
                    icon: const Icon(Icons.play_arrow_rounded, size: 30),
                    label: const Text('Resume'),
                  ),
                  const SizedBox(height: 14),
                  TextButton.icon(
                    key: const Key('restart'),
                    onPressed: onRestart,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Restart'),
                  ),
                  TextButton.icon(
                    key: const Key('back-to-menu'),
                    onPressed: onMenu,
                    icon: const Icon(Icons.home_outlined),
                    label: const Text('Back to menu'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
