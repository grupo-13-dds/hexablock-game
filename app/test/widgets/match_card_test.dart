import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/widgets/match_card.dart';

/// The pop-up holding one line, on a device that [disableAnimations] or
/// not.
Widget _card({bool disableAnimations = false}) => MediaQuery(
  data: MediaQueryData(disableAnimations: disableAnimations),
  child: const MaterialApp(
    home: Scaffold(body: MatchCard(children: [Text('Inside')])),
  ),
);

void main() {
  group('MatchCard', () {
    testWidgets('should_open_with_a_motion_when_it_appears', (tester) async {
      // Rule: APP-07.
      // Arrange
      // Act
      await tester.pumpWidget(_card());

      // Assert
      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('should_show_at_once_when_animations_are_disabled', (
      tester,
    ) async {
      // Rule: APP-07.
      // Arrange
      // Act
      await tester.pumpWidget(_card(disableAnimations: true));

      // Assert
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('should_scroll_its_content_when_the_screen_is_short', (
      tester,
    ) async {
      // Rule: APP-07.
      // Arrange
      tester.view.physicalSize = const Size(390, 200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      // Act
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MatchCard(children: [SizedBox(height: 600), Text('End')]),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Assert
      expect(tester.takeException(), isNull);
    });
  });
}
