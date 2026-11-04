import '../../geometry/composite_shape.dart';
import '../../geometry/hex_cell.dart';
import '../../geometry/hex_coord.dart';
import '../../shared/piece.dart';
import 'color.dart';

/// The numbers that define a Hexa Lines game: board radius, tray size, the
/// piece catalog and the scoring weights.
///
/// Strategy pattern: the parameters the Lines rules, scoring and piece source
/// are configured with, so a rule tweak is a different config and not a new
/// class (GEN-08).
final class LinesConfig {
  /// Creates a config; every argument has the assignment's or a tentative
  /// default. A null [catalog] gets the default polyhexes.
  LinesConfig({
    this.radius = 4,
    this.traySize = 3,
    List<(Piece<Color>, int)>? catalog,
    // TENTATIVE (OPEN-12): team to confirm
    this.pointsPerCell = 1,
    // TENTATIVE (OPEN-12): team to confirm
    this.pointsPerLine = 10,
    // TENTATIVE (OPEN-12): team to confirm
    this.streakFactor = 2,
  }) : catalog = List.unmodifiable(catalog ?? _defaultCatalog()) {
    if (radius < 1) {
      throw ArgumentError.value(radius, 'radius', 'must be at least 1');
    }
    if (traySize < 1) {
      throw ArgumentError.value(traySize, 'traySize', 'must be at least 1');
    }
    if (this.catalog.isEmpty) {
      throw ArgumentError.value(catalog, 'catalog', 'must not be empty');
    }
    if (this.catalog.any((entry) => entry.$2 <= 0)) {
      throw ArgumentError.value(catalog, 'catalog', 'weights must be positive');
    }
    if (pointsPerCell < 0) {
      throw ArgumentError.value(
        pointsPerCell,
        'pointsPerCell',
        'must not be negative',
      );
    }
    if (pointsPerLine < 0) {
      throw ArgumentError.value(
        pointsPerLine,
        'pointsPerLine',
        'must not be negative',
      );
    }
    if (streakFactor < 1) {
      throw ArgumentError.value(
        streakFactor,
        'streakFactor',
        'must be at least 1',
      );
    }
  }

  /// Board radius; the assignment fixes it at 4 (61 cells).
  final int radius;

  /// How many pieces the tray offers at once; the assignment fixes it at 3.
  final int traySize;

  /// The pieces the tray is dealt from, each with its draw weight.
  final List<(Piece<Color>, int)> catalog;

  /// Points for every cell placed.
  final int pointsPerCell;

  /// Points for every cleared line, multiplied by the number of lines cleared
  /// together (the combo).
  final int pointsPerLine;

  /// Multiplier applied to a turn's points while the streak is at least 2.
  final int streakFactor;

  // TENTATIVE (OPEN-12): team to confirm the shapes, colors and weights.
  static List<(Piece<Color>, int)> _defaultCatalog() => [
    (_piece(Color.red, [const HexCoord(0, 0)]), 1),
    (_piece(Color.orange, _line(2)), 1),
    (_piece(Color.yellow, _line(3)), 1),
    (
      _piece(Color.green, [
        const HexCoord(0, 0),
        const HexCoord(1, 0),
        const HexCoord(0, 1),
      ]),
      1,
    ),
    (_piece(Color.blue, _line(4)), 1),
    (_piece(Color.purple, _line(5)), 1),
  ];

  static List<HexCoord> _line(int length) => [
    for (var q = 0; q < length; q++) HexCoord(q, 0),
  ];

  static Piece<Color> _piece(Color color, List<HexCoord> cells) =>
      Piece<Color>(CompositeShape([for (final c in cells) HexCell(c)]), color);
}
