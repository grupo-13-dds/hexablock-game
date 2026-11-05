import 'package:domain/geometry/hex_shape_composite.dart';
import 'package:domain/geometry/hex_shape_cell.dart';
import 'package:domain/geometry/hex_coord.dart';

/// Outlines that tests use to set up boards and pieces by hand.
final class TestShapes {
  TestShapes._();

  /// A hexagon of [radius] rings around the origin (radius 0 is one cell).
  static HexShapeComposite hexagon(int radius) {
    final cells = <HexShapeCell>[];
    for (var q = -radius; q <= radius; q++) {
      for (var r = -radius; r <= radius; r++) {
        if ((-q - r).abs() <= radius) cells.add(HexShapeCell(HexCoord(q, r)));
      }
    }
    return HexShapeComposite(cells);
  }

  /// A parallelogram of [width] columns and [height] rows, from the origin.
  static HexShapeComposite parallelogram(int width, int height) =>
      HexShapeComposite([
        for (var q = 0; q < width; q++)
          for (var r = 0; r < height; r++) HexShapeCell(HexCoord(q, r)),
      ]);

  /// A triangle with [size] cells on each side, from the origin.
  static HexShapeComposite triangle(int size) => HexShapeComposite([
    for (var q = 0; q < size; q++)
      for (var r = 0; q + r < size; r++) HexShapeCell(HexCoord(q, r)),
  ]);
}
