import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/widgets/app_icon.dart';

void main() {
  group('AppIcon', () {
    testWidgets('should_leave_no_see_through_pixel_when_rendered', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      final frame = GlobalKey();
      await tester.pumpWidget(
        Center(
          child: RepaintBoundary(key: frame, child: const AppIcon(size: 64)),
        ),
      );
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(frame),
      );

      // Act
      final pixels = await tester.runAsync(() async {
        final image = await boundary.toImage();
        final data = await image.toByteData();
        image.dispose();
        return data ?? ByteData(0);
      });

      // Assert
      final rgba = (pixels ?? ByteData(0)).buffer.asUint8List();
      final alphas = [for (var i = 3; i < rgba.length; i += 4) rgba[i]];
      expect(alphas, hasLength(64 * 64));
      expect(alphas.every((alpha) => alpha == 255), isTrue);
    });
  });
}
