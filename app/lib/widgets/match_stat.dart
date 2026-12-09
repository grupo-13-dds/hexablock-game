import 'package:flutter/material.dart';

import 'match_header.dart';

/// One figure of a finished match under its label, such as "TIME 0:24" or
/// "BEST 3,980", as the design's pop-ups show them: a small spaced label
/// in the look's muted text over the figure in the display font, with
/// tabular digits.
///
/// It draws no frame: the pop-up lays it in a panel or a dark box.
final class MatchStat extends StatelessWidget {
  /// Creates the figure [value] under [label], the label in [labelColor]
  /// (the look's muted text) and the figure
  /// in [color], white by default.
  const MatchStat({
    super.key,
    required this.label,
    required this.value,
    required this.labelColor,
    this.color = Colors.white,
  });

  /// What the figure is, as the label shows it: "SCORE", "MOVES".
  final String label;

  /// The figure, written out.
  final String value;

  /// The label's color.
  final Color labelColor;

  /// The figure's color: white, or the look's record color for a best.
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label, style: MatchHeader.label(labelColor)),
      ),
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
