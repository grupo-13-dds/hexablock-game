import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/theme/effects_scope.dart';
import 'package:hexablock/theme/game_theme.dart';
import 'package:hexablock/widgets/neon_panel.dart';

void main() {
  group('EffectsScope', () {
    testWidgets('should_drop_a_glow_when_the_effects_turn_off_on_screen', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      final effects = ValueNotifier(true);
      addTearDown(effects.dispose);
      await tester.pumpWidget(
        EffectsScope(
          effects: effects,
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: NeonPanel(
              look: GameTheme.neonArcade,
              rim: Colors.white,
              child: SizedBox.shrink(),
            ),
          ),
        ),
      );

      // Act
      effects.value = false;
      await tester.pumpAndSettle();

      // Assert
      expect(
        tester.widget<AnimatedContainer>(find.byType(AnimatedContainer)),
        isA<AnimatedContainer>().having(
          (panel) => panel.decoration,
          'decoration',
          isA<BoxDecoration>().having(
            (box) => box.boxShadow,
            'boxShadow',
            isEmpty,
          ),
        ),
      );
    });
  });
}
