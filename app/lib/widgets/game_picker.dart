import 'package:flutter/material.dart';

import '../theme/game_theme.dart';

/// The home screen's row of games: one equal column per choice, and a lit
/// highlight behind the [selected] one that slides to a new choice.
///
/// It only lays out and highlights: each choice is a widget the home screen
/// built and wired, so a new game needs no change here.
final class GamePicker extends StatelessWidget {
  /// Creates the row of [choices], highlighting the [selected] one in
  /// [color], drawn in [look].
  const GamePicker({
    super.key,
    required this.choices,
    required this.selected,
    required this.color,
    required this.look,
  });

  /// The games to pick from, in menu order.
  final List<Widget> choices;

  /// The index, in [choices], of the highlighted game.
  final int selected;

  /// The highlight's color: the selected game's.
  final Color color;

  /// The colors it is drawn in.
  final GameTheme look;

  /// The room between two choices.
  static const double _gap = 8;

  /// The highlight's slide, quick to start as the design's motion asks.
  static const Curve _curve = Cubic(0.1, 0.9, 0.25, 1);

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            (constraints.maxWidth - _gap * (choices.length - 1)) /
            choices.length;
        return Stack(
          children: [
            AnimatedPositioned(
              duration: still
                  ? Duration.zero
                  : const Duration(milliseconds: 380),
              curve: _curve,
              left: selected * (width + _gap),
              top: 0,
              bottom: 0,
              width: width,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: color, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.18),
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                for (var i = 0; i < choices.length; i++) ...[
                  if (i > 0) const SizedBox(width: _gap),
                  SizedBox(width: width, child: choices[i]),
                ],
              ],
            ),
          ],
        );
      },
    );
  }
}
