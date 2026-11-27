import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/screens/victory_screen.dart';

/// Opens a first screen, then the victory screen on top of it, the way a
/// match screen does; [onAction] is what "New game" calls.
Future<void> _openVictory(
  WidgetTester tester, {
  VoidCallback onAction = _nothing,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => VictoryScreen(
                result: 'Score: 2048',
                actionLabel: 'New game',
                onAction: onAction,
              ),
            ),
          ),
          child: const Text('First screen'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('First screen'));
  await tester.pumpAndSettle();
}

void _nothing() {}

void main() {
  group('VictoryScreen', () {
    testWidgets('should_show_the_score_when_the_match_is_won', (tester) async {
      // Arrange
      // Act
      await _openVictory(tester);

      // Assert
      expect(find.text('Score: 2048'), findsOneWidget);
    });

    testWidgets('should_start_a_new_game_when_new_game_is_pressed', (
      tester,
    ) async {
      // Arrange
      var newGames = 0;
      await _openVictory(tester, onAction: () => newGames++);

      // Act
      await tester.tap(find.text('New game'));
      await tester.pumpAndSettle();

      // Assert
      expect(newGames, 1);
      expect(find.text('Score: 2048'), findsNothing);
    });

    testWidgets('should_return_to_the_first_screen_when_menu_is_pressed', (
      tester,
    ) async {
      // Arrange
      await _openVictory(tester);

      // Act
      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('First screen'), findsOneWidget);
    });
  });
}
