import 'package:flutter/material.dart';

import '../theme/game_theme.dart';

/// The screen shown when a match is lost: its score, a retry, or back to
/// the menu (APP-07).
///
/// A match screen opens it when its match reaches `PhaseView.lost`, so
/// it serves every game.
final class DefeatScreen extends StatelessWidget {
  /// Creates the screen of a match lost with [score]; "Retry" closes it and
  /// calls [onRetry].
  const DefeatScreen({
    super.key,
    required this.score,
    required this.onRetry,
    this.look = GameTheme.neonArcade,
  });

  /// The colors the screen is drawn in.
  final GameTheme look;

  /// The match's final score.
  final int score;

  /// Starts the match again, on the screen below this one.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return look.onGround(
      Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Game over', style: text.displaySmall),
                const SizedBox(height: 16),
                Text('Score: $score', style: text.headlineSmall),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onRetry();
                  },
                  child: const Text('Retry'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () =>
                      Navigator.of(context).popUntil((route) => route.isFirst),
                  child: const Text('Menu'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
