import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'i_cell_style.dart';

/// Keeps one image of each cell look a screen draws, so a cell is drawn by
/// its style once and copied afterwards.
///
/// A look is a cell's shape, its color and its label. The shape is read
/// from the cell's corners, measured from the corner of their bounds, so
/// every cell of the same shape and size shares one image whatever the
/// grid: one for a board of hexagons, two for triangles pointing up and
/// down, one per cell for a board whose cells all differ. Each image is
/// drawn by the [ICellStyle] the cache is given, with room around the
/// outline, so a cell looks exactly as the style draws it.
///
/// Drawing a blurred glow costs the most on a phone, and a board in motion
/// is drawn again on every frame; copying an image costs little. The
/// images are drawn at the screen's [pixelRatio] and dropped when it or
/// the player's visual effects change; [dispose] frees them with the
/// screen.
final class CellImageCache {
  /// Creates the cache drawing each look in [style], and dropping its
  /// images when [effects] changes.
  CellImageCache({
    required ICellStyle style,
    required ValueListenable<bool> effects,
  }) : _style = style,
       _effects = effects {
    _effects.addListener(_clear);
  }

  final ICellStyle _style;
  final ValueListenable<bool> _effects;
  final Map<_Look, _CellImage> _images = {};
  double _pixelRatio = 1;

  /// The room drawn around a cell's outline, as a share of its longest
  /// side, so a style that draws past the outline is never cut.
  static const double _margin = 0.25;

  /// How finely two cells' corners must match to share an image: a
  /// hundredth of a pixel.
  static const double _precision = 100;

  /// Device pixels per logical pixel, the resolution the images are drawn
  /// at. A change drops every image, so the next paint draws them sharp.
  set pixelRatio(double ratio) {
    if (ratio == _pixelRatio) return;
    _pixelRatio = ratio;
    _clear();
  }

  /// Paints the cell whose corners, in pixels, are [corners], in [color],
  /// with [label] on it; [paintLabel] draws the label on a canvas around
  /// the cell's center, the average of its corners.
  void paint(
    Canvas canvas,
    List<Offset> corners,
    Color color, {
    String label = '',
    void Function(Canvas canvas, Offset center) paintLabel = _noLabel,
  }) {
    final bounds = Rect.fromPoints(
      corners.reduce(
        (a, b) => Offset(a.dx < b.dx ? a.dx : b.dx, a.dy < b.dy ? a.dy : b.dy),
      ),
      corners.reduce(
        (a, b) => Offset(a.dx > b.dx ? a.dx : b.dx, a.dy > b.dy ? a.dy : b.dy),
      ),
    );
    final look = _Look(
      [
        for (final corner in corners) ...[
          ((corner.dx - bounds.left) * _precision).round(),
          ((corner.dy - bounds.top) * _precision).round(),
        ],
      ],
      color.toARGB32(),
      label,
    );
    _images
        .putIfAbsent(
          look,
          () => _draw(corners, bounds, color, label, paintLabel),
        )
        .paintAt(canvas, bounds.topLeft);
  }

  static void _noLabel(Canvas canvas, Offset center) {}

  /// Draws the look of the cell at [corners], inside [bounds], once.
  _CellImage _draw(
    List<Offset> corners,
    Rect bounds,
    Color color,
    String label,
    void Function(Canvas canvas, Offset center) paintLabel,
  ) {
    final margin = bounds.longestSide * _margin;
    final area = bounds.inflate(margin);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..scale(_pixelRatio)
      ..translate(-area.left, -area.top);
    _style.paintCell(canvas, Path()..addPolygon(corners, true), color);
    if (label.isNotEmpty) {
      var center = Offset.zero;
      for (final corner in corners) {
        center += corner;
      }
      paintLabel(canvas, center / corners.length.toDouble());
    }
    final picture = recorder.endRecording();
    // A board squeezed to nothing still gets an image, of one pixel.
    final image = picture.toImageSync(
      max(1, (area.width * _pixelRatio).ceil()),
      max(1, (area.height * _pixelRatio).ceil()),
    );
    picture.dispose();
    return _CellImage(image, area.topLeft - bounds.topLeft, 1 / _pixelRatio);
  }

  /// Drops every image, freeing it.
  void _clear() {
    for (final image in _images.values) {
      image.dispose();
    }
    _images.clear();
  }

  /// Frees every image and stops following the visual effects.
  void dispose() {
    _effects.removeListener(_clear);
    _clear();
  }
}

/// One cell look: its corners from their bounds' corner in hundredths of
/// a pixel, its color and its label.
final class _Look {
  _Look(this.corners, this.color, this.label);

  final List<int> corners;
  final int color;
  final String label;

  @override
  bool operator ==(Object other) =>
      other is _Look &&
      other.color == color &&
      other.label == label &&
      listEquals(other.corners, corners);

  @override
  int get hashCode => Object.hash(color, label, Object.hashAll(corners));
}

/// A look's image, drawn [_offset] from its cell's bounds' corner and
/// scaled by [_scale] back to logical pixels.
final class _CellImage {
  _CellImage(this._image, this._offset, this._scale);

  final ui.Image _image;
  final Offset _offset;
  final double _scale;

  static final Paint _paint = Paint()..filterQuality = FilterQuality.low;

  /// Copies the image onto [canvas] for the cell whose bounds start at
  /// [topLeft].
  void paintAt(Canvas canvas, Offset topLeft) {
    final at = topLeft + _offset;
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(_scale)
      ..drawImage(_image, Offset.zero, _paint)
      ..restore();
  }

  void dispose() => _image.dispose();
}
