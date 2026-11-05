import 'package:domain/geometry/composite_shape.dart';
import 'package:domain/geometry/hex_cell.dart';
import 'package:domain/geometry/hex_coord.dart';

/// Outlines that tests use to set up boards and pieces by hand.
final class TestShapes {
  TestShapes._();

  /// A hexagon of [radius] rings around the origin (radius 0 is one cell).
  static CompositeShape hexagon(int radius) {
    final cells = <HexCell>[];
    for (var q = -radius; q <= radius; q++) {
      for (var r = -radius; r <= radius; r++) {
        if ((-q - r).abs() <= radius) cells.add(HexCell(HexCoord(q, r)));
      }
    }
    return CompositeShape(cells);
  }

  /// A parallelogram of [width] columns and [height] rows, from the origin.
  static CompositeShape parallelogram(int width, int height) => CompositeShape([
    for (var q = 0; q < width; q++)
      for (var r = 0; r < height; r++) HexCell(HexCoord(q, r)),
  ]);

  /// A triangle with [size] cells on each side, from the origin.
  static CompositeShape triangle(int size) => CompositeShape([
    for (var q = 0; q < size; q++)
      for (var r = 0; q + r < size; r++) HexCell(HexCoord(q, r)),
  ]);
}
