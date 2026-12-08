import 'package:flutter/material.dart';

import '../theme/game_theme.dart';
import 'match_card.dart';

/// The pop-up shown over a won match: its result, what to play next, or
/// back to the menu (APP-07).
///
/// A match screen shows it over the board while its match is
/// `PhaseView.won`, so it serves every game: Merge offers to keep playing
/// with its score, and a new game as its [extraAction] (MRG-08); Fit the
/// next level with its stars, drawn as a `StarRating` [badge]. It is a
/// [MatchCard], as the pause is: the glowing title, the badge, the result,
/// the main button in the accent, then the extra action, if any, and the
/// menu.
final class VictoryOverlay extends StatelessWidget {
  /// Creates the pop-up of a match won with [result]; the [actionLabel]
  /// button calls [onAction].
  const VictoryOverlay({
    super.key,
    required this.result,
    required this.actionLabel,
    required this.onAction,
    this.look = GameTheme.neonArcade,
    this.badge = const SizedBox.shrink(),
    this.extraAction = const SizedBox.shrink(),
  });

  /// The colors the pop-up is drawn in.
  final GameTheme look;

  /// What shows above the result, such as a Fit level's stars; nothing by
  /// default.
  final Widget badge;

  /// The match's result, as the game counts it ("Score: 2048", "Stars: 3").
  final String result;

  /// What a game offers besides the main button and the menu, such as
  /// Merge's new game; nothing by default.
  final Widget extraAction;

  /// What the main button says: "Keep playing", "Next level".
  final String actionLabel;

  /// Plays on: the same match, or the next level. The match screen hides
  /// the pop-up once its match is no longer won.
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MatchCard(
      key: const Key('victory-overlay'),
      look: look,
      children: [
        Text(
          'You win!',
          style: const TextStyle()
              .merge(text.displaySmall)
              .copyWith(
                color: look.accent,
                shadows: [Shadow(color: look.accent, blurRadius: 24)],
              ),
        ),
        const SizedBox(height: 16),
        badge,
        const SizedBox(height: 8),
        Text(result, style: text.headlineSmall),
        const SizedBox(height: 24),
        FilledButton(
          key: const Key('victory-action'),
          style: FilledButton.styleFrom(
            backgroundColor: look.accent,
            foregroundColor: look.board,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
            textStyle: text.titleLarge,
          ),
          onPressed: onAction,
          child: Text(actionLabel),
        ),
        const SizedBox(height: 8),
        extraAction,
        TextButton(
          onPressed: () =>
              Navigator.of(context).popUntil((route) => route.isFirst),
          child: const Text('Menu'),
        ),
      ],
    );
  }
}
