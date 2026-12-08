import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/widgets/effects_cell_style.dart';
import 'package:hexablock/widgets/i_cell_style.dart';

void main() {
  group('EffectsCellStyle', () {
    test('should_paint_like_plain_style_when_effects_are_off', () {
      // Rule: APP-01.
      // Arrange
      final effects = ValueNotifier(true);
      final rich = _FakeCellStyle();
      final plain = _FakeCellStyle();
      final style = EffectsCellStyle(
        effects: effects,
        rich: rich,
        plain: plain,
      );
      final canvas = Canvas(PictureRecorder());

      // Act
      effects.value = false;
      style.paintCell(canvas, Path(), const Color(0xFF3DFFD0));

      // Assert
      expect([rich.painted, plain.painted], [0, 1]);
    });

    test('should_paint_like_rich_style_when_effects_are_on', () {
      // Rule: APP-01.
      // Arrange
      final rich = _FakeCellStyle();
      final plain = _FakeCellStyle();
      final style = EffectsCellStyle(
        effects: ValueNotifier(true),
        rich: rich,
        plain: plain,
      );

      // Act
      style.paintCell(
        Canvas(PictureRecorder()),
        Path(),
        const Color(0xFF3DFFD0),
      );

      // Assert
      expect([rich.painted, plain.painted], [1, 0]);
    });
  });
}

/// Counts the cells it is asked to paint, and paints nothing.
final class _FakeCellStyle implements ICellStyle {
  int painted = 0;

  @override
  void paintCell(Canvas canvas, Path outline, Color color) => painted++;
}
