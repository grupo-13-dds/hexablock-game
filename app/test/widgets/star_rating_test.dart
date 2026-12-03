import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/theme/game_theme.dart';
import 'package:hexablock/widgets/star_rating.dart';

void main() {
  group('StarRating', () {
    testWidgets('should_tell_how_many_stars_were_earned_when_shown', (
      tester,
    ) async {
      // Rule: FIT-12.
      // Arrange
      // Act
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StarRating(earned: 2, look: GameTheme.neonArcade),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Assert
      expect(find.bySemanticsLabel('2 of 3 stars'), findsOneWidget);
    });
  });
}
