import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/widgets/defeat_overlay.dart';

/// Opens a first screen, then a match screen on top of it showing the
/// defeat pop-up; [onRetry] is what "Retry" calls.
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
              builder: (_) =>
                  Scaffold(body: DefeatOverlay(score: 141, onRetry: onRetry)),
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
  group('DefeatOverlay', () {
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
