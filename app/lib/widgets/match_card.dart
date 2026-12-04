import 'package:flutter/material.dart';

import '../theme/game_theme.dart';

/// A pop-up over a match: the board darkened behind a rounded card holding
/// [children] in a column.
///
/// The one look of the pause, victory and defeat pop-ups, so the end of a
/// match opens over the board the way the pause does, without leaving the
/// screen. A plain veil, not a blur: a backdrop blur over the board re-blurs
/// it on every frame of the screen's opening, and a kept match opens paused
/// or over.
final class MatchCard extends StatelessWidget {
  /// Creates the pop-up holding [children], in [look].
  const MatchCard({
    super.key,
    required this.children,
    this.look = GameTheme.neonArcade,
  });

  /// What the card shows, top to bottom.
  final List<Widget> children;

  /// The colors it is drawn in.
  final GameTheme look;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: look.board.withValues(alpha: 0.8),
    child: Center(
      // A short screen scrolls the card rather than overflow it.
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: look.card,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: look.boardRim, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: look.accent.withValues(alpha: 0.2),
                blurRadius: 30,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(36, 28, 36, 20),
            child: Column(mainAxisSize: MainAxisSize.min, children: children),
          ),
        ),
      ),
    ),
  );
}
