import 'package:flutter/material.dart';

import '../theme/game_theme.dart';
import '../theme/effects_scope.dart';

/// A panel of the neon design: a dark violet gradient, a lit rim and a
/// soft glow, the ground of cards and boxes laid on a screen.
///
/// The rim and the glow take [rim]: the look's [GameTheme.boardRim], or a
/// color of its own, such as the featured game's.
final class NeonPanel extends StatelessWidget {
  /// Creates the panel around [child], drawn in [look], with its corners
  /// rounded by [radius], [padding] inside and its rim in [rim].
  const NeonPanel({
    super.key,
    required this.child,
    required this.look,
    required this.rim,
    this.radius = 20,
    this.padding = const EdgeInsets.all(22),
  });

  /// What the panel holds.
  final Widget child;

  /// The colors it is drawn in.
  final GameTheme look;

  /// The color of the rim and its glow.
  final Color rim;

  /// How round its corners are.
  final double radius;

  /// The room between the rim and [child].
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [look.panelTop, look.panelBottom],
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: rim, width: 1.5),
        boxShadow: EffectsScope.glows(context, [
          BoxShadow(color: rim.withValues(alpha: 0.18), blurRadius: 14),
        ]),
      ),
      child: child,
    );
  }
}
