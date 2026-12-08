import 'package:flutter/material.dart';

import '../theme/game_theme.dart';
import 'match_header.dart';

/// One figure of a finished match under its label, such as "TIME 0:24" or
/// "BEST 3,980", as the design's pop-ups show them: a small spaced label
/// in the look's muted text over the figure in the display font, with
/// tabular digits.
///
/// It draws no frame: the pop-up lays it in a panel or a dark box.
final class MatchStat extends StatelessWidget {
  /// Creates the figure [value] under [label], drawn in [look]; the figure
  /// in [color], white by default.
  const MatchStat({
    super.key,
    required this.label,
    required this.value,
    required this.look,
    this.color = Colors.white,
  });

  /// What the figure is, as the label shows it: "SCORE", "MOVES".
  final String label;

  /// The figure, written out.
  final String value;

  /// The colors it is drawn in.
  final GameTheme look;

  /// The figure's color: white, or the look's record color for a best.
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(label, style: MatchHeader.label(look)),
      const SizedBox(height: 4),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          value,
          style: MatchHeader.figures.copyWith(
            fontSize: 26,
            height: 1.15,
            color: color,
          ),
        ),
      ),
    ],
  );
}
