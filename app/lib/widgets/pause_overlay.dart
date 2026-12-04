import 'package:flutter/material.dart';

/// What a paused match shows over its board: a see-through gray layer, the
/// pause symbol in the middle with "Resume" under it, then restarting and
/// going back to the menu.
///
/// Layout B of the pause screen, chosen by the team: an empty top, the
/// symbol and its word in the middle, the other two choices below. Shared by
/// every match screen, which passes what each choice does. Back to the menu
/// leaves the match paused and kept, as the system's back does.
final class PauseOverlay extends StatelessWidget {
  /// Creates the overlay; [onResume], [onRestart] and [onMenu] run when the
  /// player picks each choice.
  const PauseOverlay({
    super.key,
    required this.onResume,
    required this.onRestart,
    required this.onMenu,
  });

  /// Plays on from where the match was paused.
  final VoidCallback onResume;

  /// Deals a new match, or starts the level again.
  final VoidCallback onRestart;

  /// Leaves the screen; the match stays paused and kept.
  final VoidCallback onMenu;

  /// The see-through gray laid over the board.
  static final Color _veil = Colors.grey.shade900.withValues(alpha: 0.6);

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      key: const Key('pause-overlay'),
      color: _veil,
      child: Column(
        children: [
          const Spacer(flex: 2),
          InkWell(
            key: const Key('resume'),
            onTap: onResume,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.pause_circle_outline,
                    size: 112,
                    color: Colors.white,
                  ),
                  const Text(
                    'Resume',
                    style: TextStyle(fontSize: 28, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          TextButton.icon(
            key: const Key('restart'),
            onPressed: onRestart,
            icon: const Icon(Icons.refresh, color: Colors.white),
            label: const Text('Restart', style: TextStyle(color: Colors.white)),
          ),
          TextButton.icon(
            key: const Key('back-to-menu'),
            onPressed: onMenu,
            icon: const Icon(Icons.home_outlined, color: Colors.white),
            label: const Text(
              'Back to menu',
              style: TextStyle(color: Colors.white),
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
