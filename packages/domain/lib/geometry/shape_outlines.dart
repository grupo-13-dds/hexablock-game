import 'composite_shape.dart';
import 'hex_cell.dart';
import 'hex_coord.dart';

/// Ready-made outlines, each a [CompositeShape] of [HexCell]s.
///
/// A hexagon is only one outline among several, so a board never assumes its
/// shape (D-28).
final class ShapeOutlines {
  ShapeOutlines._();

  /// A hexagon of [radius] rings around the origin: radius 0 is one cell and
  /// radius 4 is 61 cells.
  static CompositeShape hexagon(int radius) {
    if (radius < 0) {
      throw ArgumentError.value(radius, 'radius', 'must not be negative');
    }
    final cells = <HexCell>[];
    for (var q = -radius; q <= radius; q++) {
      for (var r = -radius; r <= radius; r++) {
        if ((-q - r).abs() <= radius) cells.add(HexCell(HexCoord(q, r)));
      }
    }
    return CompositeShape(cells);
  }

  /// A parallelogram of [width] columns and [height] rows, from the origin.
  static CompositeShape parallelogram(int width, int height) {
    _requirePositive(width, 'width');
    _requirePositive(height, 'height');
    return CompositeShape([
      for (var q = 0; q < width; q++)
        for (var r = 0; r < height; r++) HexCell(HexCoord(q, r)),
    ]);
  }

  /// A triangle with [size] cells on each side, from the origin.
  static CompositeShape triangle(int size) {
    _requirePositive(size, 'size');
    return CompositeShape([
      for (var q = 0; q < size; q++)
        for (var r = 0; q + r < size; r++) HexCell(HexCoord(q, r)),
    ]);
  }

  static void _requirePositive(int value, String name) {
    if (value <= 0) {
      throw ArgumentError.value(value, name, 'must be positive');
    }
  }
}
