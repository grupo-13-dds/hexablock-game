import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/theme/game_theme.dart';
import 'package:hexablock/widgets/skeleton.dart';

/// A skeleton standing in for the text "Rows" while [loading], with the
/// effects on, on a device that [disableAnimations] or not.
Widget _skeleton({required bool loading, bool disableAnimations = false}) =>
    MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Skeleton(
          effects: GameTheme.neonArcade.effects,
          loading: loading,
          shape: Skeleton.block(
            GameTheme.neonArcade.skeleton,
            width: 80,
            height: 16,
          ),
          child: const Text('Rows'),
        ),
      ),
    );

/// How opaque the skeleton's blocks are now.
double _blocksOpacity(WidgetTester tester) => tester
    .widget<Opacity>(
      find.descendant(
        of: find.byKey(const Key('skeleton')),
        matching: find.byType(Opacity),
      ),
    )
    .opacity;

void main() {
  group('Skeleton', () {
    testWidgets('should_show_the_blocks_when_the_content_is_loading', (
      tester,
    ) async {
      // Rule: API-03.
      // Arrange
      // Act
      await tester.pumpWidget(_skeleton(loading: true));

      // Assert
      expect(
        [
          find.byKey(const Key('skeleton')).evaluate().length,
          find.text('Rows').evaluate().length,
        ],
        [1, 0],
      );
    });

    testWidgets('should_replace_the_blocks_with_the_content_when_it_arrives', (
      tester,
    ) async {
      // Rule: API-03.
      // Arrange
      await tester.pumpWidget(_skeleton(loading: true));

      // Act
      await tester.pumpWidget(_skeleton(loading: false));
      await tester.pump(Skeleton.fade + const Duration(milliseconds: 1));
      await tester.pump();

      // Assert
      expect(
        [
          find.byKey(const Key('skeleton')).evaluate().length,
          find.text('Rows').evaluate().length,
        ],
        [0, 1],
      );
    });

    testWidgets('should_pulse_the_blocks_when_the_content_is_loading', (
      tester,
    ) async {
      // Rule: API-03.
      // Arrange
      await tester.pumpWidget(_skeleton(loading: true));

      // Act
      await tester.pump(Skeleton.pulse ~/ 2);

      // Assert
      expect(_blocksOpacity(tester), closeTo(0.4, 0.01));
    });

    testWidgets('should_hold_the_blocks_still_when_animations_are_disabled', (
      tester,
    ) async {
      // Rule: API-03.
      // Arrange
      await tester.pumpWidget(
        _skeleton(loading: true, disableAnimations: true),
      );

      // Act
      await tester.pump(Skeleton.pulse ~/ 2);

      // Assert
      expect(
        [tester.hasRunningAnimations, _blocksOpacity(tester)],
        [false, 1.0],
      );
    });
  });
}
