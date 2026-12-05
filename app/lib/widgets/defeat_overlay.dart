import 'package:flutter/material.dart';

import '../theme/game_theme.dart';
import 'match_card.dart';

/// The pop-up shown over a lost match: its score, a retry, or back to the
/// menu (APP-07).
///
/// A match screen shows it over the board while its match is
/// `PhaseView.lost`, so it serves every game. It is a [MatchCard], as the
/// pause is.
final class DefeatOverlay extends StatelessWidget {
  /// Creates the pop-up of a match lost with [score]; "Retry" calls
  /// [onRetry].
  const DefeatOverlay({
    super.key,
    required this.score,
    required this.onRetry,
    this.look = GameTheme.neonArcade,
  });

  /// The colors the pop-up is drawn in.
  final GameTheme look;

  /// The match's final score.
  final int score;

  /// Starts the match again. The match screen hides the pop-up once its
  /// match is no longer lost.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MatchCard(
      key: const Key('defeat-overlay'),
      look: look,
      children: [
        Text('Game over', style: text.headlineLarge),
        const SizedBox(height: 12),
        Text('Score: $score', style: text.headlineSmall),
        const SizedBox(height: 24),
        FilledButton(
          key: const Key('retry'),
          style: FilledButton.styleFrom(
            backgroundColor: look.accent,
            foregroundColor: look.board,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
            textStyle: text.titleLarge,
          ),
          onPressed: onRetry,
          child: const Text('Retry'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () =>
              Navigator.of(context).popUntil((route) => route.isFirst),
          child: const Text('Menu'),
        ),
      ],
    );
  }
}
