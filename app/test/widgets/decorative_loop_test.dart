import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/theme/game_theme.dart';
import 'package:hexablock/widgets/decorative_loop.dart';

/// A loop in a look whose effects follow [effects], on a device that
/// [disableAnimations] or not; it says whether it runs.
Widget _loop(ValueNotifier<bool> effects, {bool disableAnimations = false}) =>
    MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: DecorativeLoop(
          look: GameTheme.neonArcade.withEffects(effects),
          period: const Duration(seconds: 1),
          builder: (context, progress, running) =>
              Text(running ? 'running' : 'still'),
        ),
      ),
    );

void main() {
  group('DecorativeLoop', () {
    testWidgets('should_run_when_the_effects_are_on', (tester) async {
      // Rule: APP-07.
      // Arrange
      // Act
      await tester.pumpWidget(_loop(ValueNotifier(true)));

      // Assert
      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('should_stand_still_when_the_effects_are_off', (tester) async {
      // Rule: APP-07.
      // Arrange
      // Act
      await tester.pumpWidget(_loop(ValueNotifier(false)));

      // Assert
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('should_stand_still_when_animations_are_disabled', (
      tester,
    ) async {
      // Rule: APP-07.
      // Arrange
      // Act
      await tester.pumpWidget(
        _loop(ValueNotifier(true), disableAnimations: true),
      );

      // Assert
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('should_stop_when_the_effects_are_turned_off', (tester) async {
      // Rule: APP-07.
      // Arrange
      final effects = ValueNotifier(true);
      await tester.pumpWidget(_loop(effects));

      // Act
      effects.value = false;
      await tester.pump();

      // Assert
      expect(find.text('still'), findsOneWidget);
    });
  });
}
