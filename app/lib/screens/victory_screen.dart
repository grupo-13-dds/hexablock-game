import 'package:flutter/material.dart';

import '../theme/game_theme.dart';

/// The screen shown when a match is won: its result, what to play next, or
/// back to the menu (APP-07).
///
/// A match screen opens it when its match reaches `PhaseView.won`, so
/// it serves every game: Merge offers a new game with its score, Fit the
/// next level with its stars, drawn as a `StarRating` [badge]. It is drawn
/// in the look: the glowing title, the badge, the result, then the main
/// button in the accent.
final class VictoryScreen extends StatelessWidget {
  /// Creates the screen of a match won with [result]; the [actionLabel]
  /// button closes it and calls [onAction].
  const VictoryScreen({
    super.key,
    required this.result,
    required this.actionLabel,
    required this.onAction,
    this.look = GameTheme.neonArcade,
    this.badge = const SizedBox.shrink(),
  });

  /// The colors the screen is drawn in.
  final GameTheme look;

  /// What shows above the result, such as a Fit level's stars; nothing by
  /// default.
  final Widget badge;

  /// The match's result, as the game counts it ("Score: 2048", "Stars: 3").
  final String result;

  /// What the main button says: "New game", "Next level".
  final String actionLabel;

  /// Plays on, from the screen below this one.
  final VoidCallback onAction;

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
                Text(
                  'You win!',
                  style: const TextStyle()
                      .merge(text.displayMedium)
                      .copyWith(
                        color: look.accent,
                        shadows: [Shadow(color: look.accent, blurRadius: 24)],
                      ),
                ),
                const SizedBox(height: 20),
                badge,
                const SizedBox(height: 12),
                Text(result, style: text.headlineSmall),
                const SizedBox(height: 32),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: look.accent,
                    foregroundColor: look.board,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 14,
                    ),
                    textStyle: text.titleLarge,
                  ),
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
        ),
      ),
    );
  }
}
