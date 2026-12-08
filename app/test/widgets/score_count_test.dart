import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/theme/game_theme.dart';
import 'package:hexablock/widgets/score_count.dart';

/// The count of a match won with 2,048 points, the best being 3,980, on a
/// device that [disableAnimations] or not.
Widget _count({bool disableAnimations = false}) => MediaQuery(
  data: MediaQueryData(disableAnimations: disableAnimations),
  child: const MaterialApp(
    home: Scaffold(
      body: ScoreCount(score: 2048, best: 3980, look: GameTheme.neonArcade),
    ),
  ),
);

String _shownScore(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('final-score'))).data ?? '';

void main() {
  group('ScoreCount', () {
    testWidgets('should_start_from_zero_when_the_victory_opens', (
      tester,
    ) async {
      // Rule: APP-07.
      // Arrange
      // Act
      await tester.pumpWidget(_count());

      // Assert
      expect(_shownScore(tester), '0');
    });

    testWidgets('should_end_on_the_score_when_the_count_is_over', (
      tester,
    ) async {
      // Rule: APP-07.
      // Arrange
      await tester.pumpWidget(_count());

      // Act
      await tester.pumpAndSettle();

      // Assert
      expect(_shownScore(tester), '2,048');
    });

    testWidgets('should_show_the_score_at_once_when_animations_are_disabled', (
      tester,
    ) async {
      // Rule: APP-07.
      // Arrange
      // Act
      await tester.pumpWidget(_count(disableAnimations: true));

      // Assert
      expect(_shownScore(tester), '2,048');
    });

    testWidgets('should_show_the_best_score_when_the_match_is_won', (
      tester,
    ) async {
      // Rule: APP-07.
      // Arrange
      // Act
      await tester.pumpWidget(_count());

      // Assert
      expect(find.text('Best: 3,980'), findsOneWidget);
    });
  });
}
