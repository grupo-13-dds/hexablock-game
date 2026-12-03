import 'package:flutter/material.dart';

import '../theme/game_theme.dart';

/// The bar at the bottom of the home screen: the leaderboard, the account
/// and the settings, spread evenly.
final class HomeDock extends StatelessWidget {
  /// Creates the dock holding [buttons], drawn in [look].
  const HomeDock({super.key, required this.buttons, required this.look});

  /// The dock's buttons, already wired by `main`.
  final List<Widget> buttons;

  /// The colors it is drawn in.
  final GameTheme look;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: look.card,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: look.boardRim, width: 1),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: buttons,
      ),
    ),
  );
}
