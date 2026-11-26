import 'package:flutter/material.dart';

/// The screen shown when a match is won: its result, what to play next, or
/// back to the menu (APP-07).
///
/// A match screen opens it when its match reaches `MatchPhase.victory`, so
/// it serves every game: Merge offers a new game with its score, Fit the
/// next level with its stars.
final class VictoryScreen extends StatelessWidget {
  /// Creates the screen of a match won with [result]; the [actionLabel]
  /// button closes it and calls [onAction].
  const VictoryScreen({
    super.key,
    required this.result,
    required this.actionLabel,
    required this.onAction,
  });

  /// The match's result, as the game counts it ("Score: 2048", "Stars: 3").
  final String result;

  /// What the main button says: "New game", "Next level".
  final String actionLabel;

  /// Plays on, from the screen below this one.
  final VoidCallback onAction;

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
            Text(result, style: text.headlineSmall),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop();
                onAction();
              },
              child: Text(actionLabel),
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
