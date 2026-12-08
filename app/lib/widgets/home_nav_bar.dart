import 'package:flutter/material.dart';

import '../theme/game_theme.dart';

/// The bar at the bottom of the home screen: the games, the account and
/// the settings, side by side, each an icon over its name.
///
/// `main` and the home screen wire its [items]; [item] draws one of them,
/// so every entry looks the same.
final class HomeNavBar extends StatelessWidget {
  /// Creates the bar holding [items], drawn in [look].
  const HomeNavBar({super.key, required this.items, required this.look});

  /// The bar's entries, in order.
  final List<Widget> items;

  /// The colors it is drawn in.
  final GameTheme look;

  /// One entry of the bar, named [key]: [icon] over [label], in [color],
  /// running [onTap].
  static Widget item({
    required Key key,
    required Widget icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) => Semantics(
    button: true,
    child: InkResponse(
      key: key,
      onTap: onTap,
      radius: 36,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconTheme(
              data: IconThemeData(color: color, size: 24),
              child: icon,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: GameTheme.bodyFont,
                fontVariations: const [FontVariation.weight(800)],
                fontSize: 12,
                color: color,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [look.panelBottom.withValues(alpha: 0.7), look.board],
      ),
      border: Border(top: BorderSide(color: look.cellEdge)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
        child: Row(
          children: [for (final entry in items) Expanded(child: entry)],
        ),
      ),
    ),
  );
}
