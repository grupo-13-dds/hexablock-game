import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/screens/defeat_screen.dart';

/// Opens a first screen, then the defeat screen on top of it, the way a
/// match screen does; [onRetry] is what "Retry" calls.
Future<void> _openDefeat(
  WidgetTester tester, {
  VoidCallback onRetry = _nothing,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => DefeatScreen(score: 141, onRetry: onRetry),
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
  group('DefeatScreen', () {
    testWidgets('should_show_the_score_when_the_match_is_lost', (tester) async {
      // Arrange
      // Act
      await _openDefeat(tester);

      // Assert
      expect(find.text('Score: 141'), findsOneWidget);
    });

    testWidgets('should_start_again_when_retry_is_pressed', (tester) async {
      // Arrange
      var retries = 0;
      await _openDefeat(tester, onRetry: () => retries++);

      // Act
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      // Assert
      expect(retries, 1);
      expect(find.text('Score: 141'), findsNothing);
    });

    testWidgets('should_return_to_the_first_screen_when_menu_is_pressed', (
      tester,
    ) async {
      // Arrange
      await _openDefeat(tester);

      // Act
      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('First screen'), findsOneWidget);
    });
  });
}
