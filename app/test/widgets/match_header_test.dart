import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/theme/game_theme.dart';
import 'package:hexablock/widgets/match_header.dart';

/// Shows a header with [buttons] square buttons and the best in its corner.
Future<void> _openHeader(WidgetTester tester, int buttons) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: MatchHeader(
        look: GameTheme.neonArcade,
        buttons: [
          for (var i = 0; i < buttons; i++)
            MatchHeader.squareButton(
              key: Key('button-$i'),
              icon: Icons.pause,
              tooltip: 'Button $i',
              look: GameTheme.neonArcade,
              onPressed: () {},
            ),
        ],
        corner: MatchHeader.best(4820, GameTheme.neonArcade.accent),
        headline: MatchHeader.score(1240, GameTheme.neonArcade),
      ),
    ),
  ),
);

void main() {
  group('MatchHeader', () {
    testWidgets('should_keep_the_best_in_place_when_the_buttons_change', (
      tester,
    ) async {
      // Rule: APP-04.
      // Arrange
      await _openHeader(tester, 3);
      final withThree = tester.getTopRight(find.byKey(const Key('best')));

      // Act
      await _openHeader(tester, 1);

      // Assert
      expect(tester.getTopRight(find.byKey(const Key('best'))), withThree);
    });

    testWidgets('should_show_the_points_gained_when_the_score_goes_up', (
      tester,
    ) async {
      // Rule: APP-06.
      // Arrange
      await tester.pumpWidget(_scored(1240));

      // Act
      await tester.pumpWidget(_scored(1420));
      await tester.pump(const Duration(milliseconds: 100));

      // Assert
      expect(find.text('+180'), findsOneWidget);
    });
  });
}

/// A header whose score is [score].
Widget _scored(int score) => MaterialApp(
  home: Scaffold(
    body: MatchHeader(
      look: GameTheme.neonArcade,
      buttons: const [],
      headline: MatchHeader.score(score, GameTheme.neonArcade),
    ),
  ),
);
