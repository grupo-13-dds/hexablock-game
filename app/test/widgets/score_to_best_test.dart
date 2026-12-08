import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/theme/game_theme.dart';
import 'package:hexablock/widgets/score_to_best.dart';

/// The figures of a match lost with [score], the best being [best].
Widget _gap(int score, int best) => MaterialApp(
  home: Scaffold(
    body: ScoreToBest(score: score, best: best, look: GameTheme.neonArcade),
  ),
);

void main() {
  group('ScoreToBest', () {
    testWidgets('should_tell_the_points_missing_when_the_score_is_below_best', (
      tester,
    ) async {
      // Rule: APP-07.
      // Arrange
      // Act
      await tester.pumpWidget(_gap(1240, 3980));
      await tester.pumpAndSettle();

      // Assert
      expect(
        find.text('2,740 points short of your best', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('should_say_it_is_the_best_when_the_score_reached_the_best', (
      tester,
    ) async {
      // Rule: APP-07.
      // Arrange
      // Act
      await tester.pumpWidget(_gap(3980, 3980));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('This is your best score'), findsOneWidget);
    });

    testWidgets('should_show_the_score_and_the_best_when_the_match_is_lost', (
      tester,
    ) async {
      // Rule: APP-07.
      // Arrange
      // Act
      await tester.pumpWidget(_gap(1240, 3980));
      await tester.pumpAndSettle();

      // Assert
      expect([
        find.text('1,240'),
        find.text('3,980'),
      ], everyElement(findsOneWidget));
    });
  });
}
