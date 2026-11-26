import 'package:flutter/material.dart';

/// The screen shown when a match is won: its score, a new game, or back to
/// the menu (APP-07).
///
/// A match screen opens it when its match reaches `MatchPhase.victory`, so
/// it serves every game. Fit's "Next level" comes with Fit's level grid.
final class VictoryScreen extends StatelessWidget {
  /// Creates the screen of a match won with [score]; "New game" closes it
  /// and calls [onNewGame].
  const VictoryScreen({
    super.key,
    required this.score,
    required this.onNewGame,
  });

  /// The match's final score.
  final int score;

  /// Starts the next match, on the screen below this one.
  final VoidCallback onNewGame;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('You win!', style: text.displaySmall),
            const SizedBox(height: 16),
            Text('Score: $score', style: text.headlineSmall),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop();
                onNewGame();
              },
              child: const Text('New game'),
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
    );
  }
}
