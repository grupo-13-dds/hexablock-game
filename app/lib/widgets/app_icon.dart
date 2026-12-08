import 'package:flutter/material.dart';

import '../theme/game_theme.dart';
import 'neon_hex.dart';

/// The app's launcher icon, as the design's `Icono` board draws it: the
/// home screen's logo of three hexagons, one above two, in the cell style,
/// over a soft mint light on the icon's deep violet ground.
///
/// It is a full square with no see-through pixel, so each platform crops
/// its own corners. The launcher pictures under `android/` and `windows/`
/// were rendered from it.
final class AppIcon extends StatelessWidget {
  /// Creates the icon [size] pixels across, in [look].
  const AppIcon({
    super.key,
    required this.size,
    this.look = GameTheme.neonArcade,
  });

  /// How wide and tall it is.
  final double size;

  /// The colors it is drawn in.
  final GameTheme look;

  /// Each hexagon's width, as a share of the icon's.
  static const double _hex = 0.27;

  /// Where each hexagon's top-left corner sits, as shares of the icon:
  /// mint on top, violet and red below.
  static const List<Offset> _spots = [
    Offset(0.365, 0.215),
    Offset(0.23, 0.449),
    Offset(0.5, 0.449),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = [look.accent, look.linesPieces[5], look.linesPieces[0]];
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: look.iconGround),
        child: Stack(
          alignment: Alignment.topLeft,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, 0.04),
                    radius: 0.5,
                    colors: [
                      look.accent.withValues(alpha: 0.2),
                      look.accent.withValues(alpha: 0),
                    ],
                    stops: const [0, 0.7],
                  ),
                ),
              ),
            ),
            for (var i = 0; i < _spots.length; i++)
              Positioned(
                left: _spots[i].dx * size,
                top: _spots[i].dy * size,
                child: NeonHex(
                  width: _hex * size,
                  color: colors[i],
                  look: look,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
