import 'package:flutter/material.dart';

import '../l10n/texts.dart';
import '../theme/game_theme.dart';
import 'i_pill_icon.dart';
import 'match_card.dart';
import 'neon_panel.dart';
import 'pill_button.dart';
import '../theme/effects_scope.dart';

/// What a paused match shows over its board: the board darkened behind a
/// mint-rimmed panel with the pause sign, "Paused", a mint Resume button,
/// then Restart and Back to menu in violet.
///
/// The design's `Pausa` board, drawn in a [MatchCard], whose opening is
/// the `Motion` board's pause. Shared by every match screen, which passes
/// what each choice does. Back to the menu leaves the match paused and
/// kept, as the system's back does.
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
  Widget build(BuildContext context) => MatchCard(
    key: const Key('pause-overlay'),
    veilColor: look.board,
    children: [
      const Spacer(),
      NeonPanel(
        look: look,
        rim: look.accent.withValues(alpha: 0.7),
        radius: 28,
        padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: _PauseSign(color: look.accent)),
            const SizedBox(height: 12),
            Text(
              Texts.of(context).paused,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: GameTheme.displayFont,
                fontVariations: const [FontVariation.weight(700)],
                fontSize: 30,
                height: 1.1,
                color: Colors.white,
                shadows: EffectsScope.glows(context, [
                  Shadow(
                    color: look.accent.withValues(alpha: 0.32),
                    blurRadius: 12,
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 6),
            // The match's time stands still while it is paused.
            Text(
              Texts.of(context).clockStops,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: look.text.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 20),
            PillButton(
              key: const Key('resume'),
              label: Texts.of(context).resume,
              look: look,
              height: 52,
              icon: const IPillIcon.before(Icons.play_arrow_rounded),
              onPressed: onResume,
            ),
            const SizedBox(height: 8),
            PillButton(
              key: const Key('restart'),
              label: Texts.of(context).restart,
              look: look,
              height: 52,
              primary: false,
              onPressed: onRestart,
            ),
            const SizedBox(height: 8),
            PillButton(
              key: const Key('back-to-menu'),
              label: Texts.of(context).backToMenu,
              look: look,
              height: 52,
              primary: false,
              onPressed: onMenu,
            ),
          ],
        ),
      ),
      const Spacer(flex: 2),
    ],
  );
}

/// The pause sign on top of the panel: two bars in a mint-rimmed rounded
/// square.
final class _PauseSign extends StatelessWidget {
  const _PauseSign({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 56,
    height: 56,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: color.withValues(alpha: 0.6), width: 1.5),
    ),
    child: Icon(Icons.pause_rounded, size: 30, color: color),
  );
}
