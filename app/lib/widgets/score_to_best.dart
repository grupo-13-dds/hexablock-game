import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/texts.dart';
import '../theme/game_theme.dart';
import 'match_header.dart';
import 'match_stat.dart';
import '../theme/effects_scope.dart';

/// A lost match's score beside the game's best, and a bar of how close it
/// came, as the design's `Derrota` board shows them.
///
/// The best is in the look's record color. The bar fills to the share of
/// the best the score reached, once the pop-up has opened (1 s); with
/// `MediaQuery.disableAnimations` it shows full at once. Under it, the
/// points still missing, or that this score is the best when it reached
/// it.
final class ScoreToBest extends StatefulWidget {
  /// Creates the figures of a match lost with [score], the best being
  /// [best], drawn in [look].
  const ScoreToBest({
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
  State<ScoreToBest> createState() => _ScoreToBestState();
}

final class _ScoreToBestState extends State<ScoreToBest>
    with SingleTickerProviderStateMixin {
  /// The wait for the pop-up to open, then the bar's fill.
  late final AnimationController _fill = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1550),
  );

  late final Animation<double> _filled = CurvedAnimation(
    parent: _fill,
    curve: const Interval(0.35, 1, curve: Cubic(0.3, 0.9, 0.3, 1)),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _fill.value = 1;
    } else if (_fill.isDismissed) {
      _fill.forward();
    }
  }

  @override
  void dispose() {
    _fill.dispose();
    super.dispose();
  }

  /// How much of the best the score reached, from 0 to 1.
  double get _reached =>
      widget.best <= 0 ? 1 : min(1, max(0, widget.score / widget.best));

  @override
  Widget build(BuildContext context) {
    final look = widget.look;
    final muted = TextStyle(
      fontSize: 13,
      color: look.text.withValues(alpha: 0.8),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: _box(
                MatchStat(
                  key: const Key('final-score'),
                  label: Texts.of(context).scoreLabel,
                  value: MatchHeader.grouped(widget.score),
                  labelColor: look.mutedText,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _box(
                MatchStat(
                  key: const Key('best'),
                  label: Texts.of(context).bestLabel,
                  value: MatchHeader.grouped(widget.best),
                  labelColor: look.mutedText,
                  color: look.record,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          height: 12,
          decoration: BoxDecoration(
            color: look.board,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: look.cellEdge),
          ),
          child: AnimatedBuilder(
            animation: _filled,
            builder: (context, _) => FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: _reached * _filled.value.clamp(0.0, 1.0),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  gradient: LinearGradient(colors: [look.accent, look.record]),
                  boxShadow: EffectsScope.glows(context, [
                    BoxShadow(
                      color: look.accent.withValues(alpha: 0.6),
                      blurRadius: 12,
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        if (widget.score < widget.best)
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: MatchHeader.grouped(widget.best - widget.score),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                TextSpan(text: Texts.of(context).pointsShortOfBest),
              ],
            ),
            key: const Key('to-best'),
            style: muted,
          )
        else
          Text(
            Texts.of(context).yourBestScore,
            key: const Key('to-best'),
            style: muted,
          ),
      ],
    );
  }

  /// [stat] in a dark rounded box, as the panel's figures sit.
  Widget _box(Widget stat) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: widget.look.board,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: widget.look.cellEdge),
    ),
    child: stat,
  );
}
