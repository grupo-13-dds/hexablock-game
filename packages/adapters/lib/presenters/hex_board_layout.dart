import 'dart:math';

import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/i_coord.dart';

import 'i_board_layout.dart';

/// Draws a hexagonal grid: pointy-top hexagons of radius 1, the east
/// neighbor to the right and rows going down the screen, as `HexDirection`
/// orders them.
///
/// Strategy pattern: a concrete [IBoardLayout]. The axial-to-screen formulas
/// are the standard ones for pointy-top hexagons.
// Source: Red Blob Games, "Hexagonal Grids", sections "Hex to pixel" and
// "Angles" (https://www.redblobgames.com/grids/hexagons/). Suggested by
// Claude (Opus 5.5); reviewed and tested by the team.
final class HexBoardLayout implements IBoardLayout {
  /// Creates the layout.
  const HexBoardLayout();

  @override
  List<Point<double>> cornersOf(ICoord cell) {
    final hex = HexCoord.from(cell);
    final centerX = sqrt(3) * (hex.q + hex.r / 2);
    final centerY = 1.5 * hex.r;
    return [
      for (var corner = 0; corner < 6; corner++)
        Point(
          centerX + cos(_cornerAngle(corner)),
          centerY + sin(_cornerAngle(corner)),
        ),
    ];
  }

  /// The angle of [corner], from 0 to 5: 30 degrees off the axes, so the
  /// hexagon points up and down.
  static double _cornerAngle(int corner) => pi / 180 * (60 * corner - 30);
}
