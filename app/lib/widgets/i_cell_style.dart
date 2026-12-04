import 'dart:ui';

/// How one board or piece cell is drawn, whatever its shape.
///
/// Strategy pattern: `BoardPainter`, `BoardMotionPlayer` and the tray's
/// pieces draw every cell through the style the look gives them, so a new
/// look is a new style and no painter changes. A style gets only the
/// cell's outline in pixels and its color, so it draws hexagons, squares
/// or triangles alike. It paints the whole cell, edge included, and paints
/// over whatever the cell showed before, so a motion can draw a cell again
/// in its new color. The color is opaque: a motion that fades a cell draws
/// it on a see-through layer instead.
abstract interface class ICellStyle {
  /// Paints the cell whose outline, in pixels, is [outline], in [color].
  void paintCell(Canvas canvas, Path outline, Color color);
}
