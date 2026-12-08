import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/theme/game_theme.dart';
import 'package:hexablock/widgets/neon_floor.dart';

/// The floor in a look whose effects are [on], on a device that
/// [disableAnimations] or not.
Widget _floor({required bool on, required bool disableAnimations}) =>
    MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: NeonFloor(
          look: GameTheme.neonArcade.withEffects(ValueNotifier(on)),
        ),
      ),
    );

void main() {
  group('NeonFloor', () {
    testWidgets('should_not_animate_floor_when_animations_are_disabled', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      // Act
      await tester.pumpWidget(_floor(on: true, disableAnimations: true));

      // Assert
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('should_not_animate_floor_when_effects_are_off', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      // Act
      await tester.pumpWidget(_floor(on: false, disableAnimations: false));

      // Assert
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('should_animate_floor_when_effects_are_on', (tester) async {
      // Rule: APP-01.
      // Arrange
      // Act
      await tester.pumpWidget(_floor(on: true, disableAnimations: false));

      // Assert
      expect(tester.hasRunningAnimations, isTrue);
    });
  });
}
