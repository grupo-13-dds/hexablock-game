import 'package:flutter/material.dart';

import '../theme/game_theme.dart';
import 'neon_hex.dart';

/// The app's launcher icon, as the design's `Icono` board draws it: the
/// home screen's logo of three hexagons, one above two, in the cell style,
/// over a soft mint light on the icon's deep violet ground.
///
/// [AppIcon.new] is a full square with no see-through pixel, so each
/// platform crops its own corners: the Windows `.ico` and Android's icons
/// for versions before 8 were rendered from it. Android 8 and later take an
/// adaptive icon of two layers, a ground and a mark, each 108 dp square, of
/// which the launcher shows the middle 72 dp cut to its own shape;
/// [AppIcon.ground] and [AppIcon.mark] draw them, the logo shrunk into that
/// middle, so the launcher no longer sets a square inside a white circle.
final class AppIcon extends StatelessWidget {
  /// Creates the whole icon [size] pixels across, in [look].
  const AppIcon({
    super.key,
    required this.size,
    this.look = GameTheme.neonArcade,
  }) : _ground = true,
       _mark = true,
       _shown = 1;

  /// Creates the adaptive icon's back layer [size] pixels across: the
  /// ground and its mint light, with no logo.
  const AppIcon.ground({
    super.key,
    required this.size,
    this.look = GameTheme.neonArcade,
  }) : _ground = true,
       _mark = false,
       _shown = _adaptiveShown;

  /// Creates the adaptive icon's front layer [size] pixels across: the
  /// logo alone, on see-through pixels.
  const AppIcon.mark({
    super.key,
    required this.size,
    this.look = GameTheme.neonArcade,
  }) : _ground = false,
       _mark = true,
       _shown = _adaptiveShown;

  /// How wide and tall it is.
  final double size;

  /// The colors it is drawn in.
  final GameTheme look;

  /// Whether the ground and its light are drawn.
  final bool _ground;

  /// Whether the logo is drawn.
  final bool _mark;

  /// The share of the square the launcher shows, around its middle: all of
  /// it for the whole icon, 72 of an adaptive layer's 108 dp.
  final double _shown;

  static const double _adaptiveShown = 72 / 108;

  /// Each hexagon's width, as a share of the icon's.
  static const double _hex = 0.27;

  /// Where each hexagon's top-left corner sits, as shares of the icon:
  /// mint on top, violet and red below.
  static const List<Offset> _spots = [
    Offset(0.365, 0.215),
    Offset(0.23, 0.449),
    Offset(0.5, 0.449),
  ];

  /// A share of the shown icon, placed on the whole square.
  double _onSquare(double share) => (0.5 + (share - 0.5) * _shown) * size;

  @override
  Widget build(BuildContext context) {
    final colors = [look.accent, look.linesPieces[5], look.linesPieces[0]];
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: _ground ? look.iconGround : null),
        child: Stack(
          alignment: Alignment.topLeft,
          children: [
            if (_ground)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, 0.04),
                      radius: 0.5 * _shown,
                      colors: [
                        look.accent.withValues(alpha: 0.2),
                        look.accent.withValues(alpha: 0),
                      ],
                      stops: const [0, 0.7],
                    ),
                  ),
                ),
              ),
            if (_mark)
              for (var i = 0; i < _spots.length; i++)
                Positioned(
                  left: _onSquare(_spots[i].dx),
                  top: _onSquare(_spots[i].dy),
                  child: NeonHex(
                    width: _hex * _shown * size,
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
