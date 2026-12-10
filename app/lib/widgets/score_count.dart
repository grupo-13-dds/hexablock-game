import 'package:flutter/material.dart';

import '../l10n/texts.dart';
import '../theme/game_theme.dart';
import 'match_header.dart';
import 'neon_panel.dart';
import '../theme/effects_scope.dart';

/// A won match's score, counted up in a mint-rimmed panel, with the best
/// score under it, as the design's `Victoria` board shows Merge's.
///
/// The figure counts from 0 to [score] once the pop-up has opened, as the
/// `Motion` board's score count does (1.3 s, ease out cubic); with
/// `MediaQuery.disableAnimations` it shows the score at once.
final class ScoreCount extends StatefulWidget {
  /// Creates the panel of a match won with [score], the best being [best],
  /// drawn in [look].
  const ScoreCount({
    super.key,
    required this.score,
    required this.best,
    required this.look,
  });

  /// The match's final score.
  final int score;

  /// The game's best score.
  final int best;

  /// The colors it is drawn in.
  final GameTheme look;

  @override
  State<ScoreCount> createState() => _ScoreCountState();
}

final class _ScoreCountState extends State<ScoreCount>
    with SingleTickerProviderStateMixin {
  /// The wait for the pop-up to open, then the count.
  late final AnimationController _count = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1750),
  );

  late final Animation<double> _counted = CurvedAnimation(
    parent: _count,
    curve: const Interval(0.26, 1, curve: Curves.easeOutCubic),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _count.value = 1;
    } else if (_count.isDismissed) {
      _count.forward();
    }
  }

  @override
  void dispose() {
    _count.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = widget.look;
    return NeonPanel(
      look: look,
      rim: look.accent.withValues(alpha: 0.7),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            Texts.of(context).scoreLabel,
            style: MatchHeader.label(look.mutedText),
          ),
          AnimatedBuilder(
            animation: _counted,
            builder: (context, _) => FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                MatchHeader.grouped((widget.score * _counted.value).round()),
                key: const Key('final-score'),
                style: MatchHeader.figures.copyWith(
                  fontSize: 54,
                  height: 1.15,
                  color: Colors.white,
                  shadows: EffectsScope.glows(context, [
                    Shadow(
                      color: look.scoreGlow.withValues(alpha: 0.4),
                      blurRadius: 14,
                    ),
                  ]),
                ),
              ),
            ),
          ),
          Text(
            Texts.of(context).bestScore(MatchHeader.grouped(widget.best)),
            key: const Key('best'),
            style: TextStyle(
              fontSize: 14,
              color: look.text.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}
