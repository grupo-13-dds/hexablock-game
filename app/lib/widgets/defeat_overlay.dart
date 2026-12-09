import 'package:flutter/material.dart';

import '../l10n/texts.dart';
import '../theme/game_theme.dart';
import 'i_pill_icon.dart';
import 'match_card.dart';
import 'neon_panel.dart';
import 'pill_button.dart';
import '../theme/effects_scope.dart';

/// The pop-up shown over a lost match: "No moves left", the match's
/// result, a retry, or back to the menu (APP-07).
///
/// The design's `Derrota` board, drawn in a [MatchCard]: a panel with the
/// look's danger rim and a magenta-glow title holds the [result], such as
/// the score beside the best, and the buttons sit at the bottom, "Play
/// again" in mint and the menu in violet. A match screen shows it over the
/// board while its match is `PhaseView.lost`, so it serves every game; a
/// match is lost when no move is left (LIN-09, MRG-09).
final class DefeatOverlay extends StatelessWidget {
  /// Creates the pop-up of a match lost, showing [result]; "Play again"
  /// calls [onRetry].
  const DefeatOverlay({
    super.key,
    required this.result,
    required this.onRetry,
    this.look = GameTheme.neonArcade,
  });

  /// The colors the pop-up is drawn in.
  final GameTheme look;

  /// The match's result, as the game counts it: its score beside the best.
  final Widget result;

  /// Starts the match again. The match screen hides the pop-up once its
  /// match is no longer lost.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => MatchCard(
    key: const Key('defeat-overlay'),
    veilColor: look.board,
    children: [
      const Spacer(flex: 3),
      NeonPanel(
        look: look,
        rim: look.danger,
        radius: 26,
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              Texts.of(context).noMovesLeft,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: GameTheme.displayFont,
                fontVariations: const [FontVariation.weight(700)],
                fontSize: 28,
                height: 1.15,
                color: Colors.white,
                shadows: EffectsScope.glows(context, [
                  Shadow(
                    color: look.magenta.withValues(alpha: 0.32),
                    blurRadius: 12,
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 14),
            result,
          ],
        ),
      ),
      const Spacer(),
      const SizedBox(height: 20),
      PillButton(
        key: const Key('retry'),
        label: Texts.of(context).playAgain,
        look: look,
        height: 52,
        icon: const IPillIcon.before(Icons.replay_rounded),
        onPressed: onRetry,
      ),
      const SizedBox(height: 8),
      PillButton(
        key: const Key('menu'),
        label: Texts.of(context).menu,
        look: look,
        height: 52,
        primary: false,
        onPressed: () =>
            Navigator.of(context).popUntil((route) => route.isFirst),
      ),
    ],
  );
}
