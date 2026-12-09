import 'package:flutter/material.dart';

import '../l10n/texts.dart';
import '../theme/game_theme.dart';
import 'confetti.dart';
import 'i_pill_icon.dart';
import 'match_card.dart';
import 'pill_button.dart';
import 'victory_emblem.dart';
import '../theme/effects_scope.dart';

/// The pop-up shown over a won match: the trophy, its [title], the
/// match's result, what to play next, or back to the menu (APP-07).
///
/// The design's `Victoria` board, drawn in a [MatchCard] that hides the
/// board, with the confetti falling behind. A match screen shows it over
/// the board while its match is `PhaseView.won`, so it serves every game:
/// Merge shows its counted score and offers to keep playing, with a new
/// game as one of its [extraActions] (MRG-08); Fit shows the level's stars as its
/// [badge], then its time and moves, and offers the next level. The main
/// button is mint; the extra actions, if any, and the menu are violet,
/// side by side.
final class VictoryOverlay extends StatelessWidget {
  /// Creates the pop-up of a match won, showing [result]; the
  /// [actionLabel] button calls [onAction].
  const VictoryOverlay({
    super.key,
    required this.result,
    required this.actionLabel,
    required this.onAction,
    required this.title,
    this.look = GameTheme.neonArcade,
    this.badge = const SizedBox.shrink(),
    this.extraActions = const [],
  });

  /// The colors the pop-up is drawn in.
  final GameTheme look;

  /// The headline: "You win!", or the level's "Level 6 complete!".
  final String title;

  /// What shows under the trophy, such as a Fit level's stars; nothing by
  /// default.
  final Widget badge;

  /// The match's result, as the game counts it: a score, or a level's
  /// time and moves.
  final Widget result;

  /// What a game offers besides the main button and the menu, such as
  /// Merge's new game, as violet buttons; none by default.
  final List<Widget> extraActions;

  /// What the main button says: "Keep playing", "Next level".
  final String actionLabel;

  /// Plays on: the same match, or the next level. The match screen hides
  /// the pop-up once its match is no longer won.
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final menu = PillButton(
      key: const Key('menu'),
      label: Texts.of(context).menu,
      look: look,
      height: 52,
      primary: false,
      onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
    );
    return MatchCard(
      key: const Key('victory-overlay'),
      veilColor: look.board,
      veil: 0.94,
      backdrop: Confetti(look: look),
      children: [
        VictoryEmblem(look: look),
        Center(child: badge),
        const SizedBox(height: 12),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: GameTheme.displayFont,
            fontVariations: const [FontVariation.weight(700)],
            fontSize: 34,
            height: 1.15,
            color: Colors.white,
            shadows: EffectsScope.glows(context, [
              Shadow(
                color: look.accent.withValues(alpha: 0.32),
                blurRadius: 12,
              ),
            ]),
          ),
        ),
        const SizedBox(height: 18),
        result,
        const Spacer(),
        const SizedBox(height: 20),
        PillButton(
          key: const Key('victory-action'),
          label: actionLabel,
          look: look,
          height: 52,
          icon: const IPillIcon.after(Icons.chevron_right_rounded),
          onPressed: onAction,
        ),
        const SizedBox(height: 8),
        Row(
          spacing: 12,
          children: [
            for (final action in [...extraActions, menu])
              Expanded(child: action),
          ],
        ),
      ],
    );
  }
}
