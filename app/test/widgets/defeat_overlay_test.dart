import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/widgets/defeat_overlay.dart';

/// Opens a first screen, then a match screen on top of it showing the
/// defeat pop-up; [onRetry] is what "Play again" calls.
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
              builder: (_) => Scaffold(
                body: DefeatOverlay(
                  result: const Text('Score: 141'),
                  onRetry: onRetry,
                ),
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
  group('DefeatOverlay', () {
    testWidgets('should_show_the_result_when_the_match_is_lost', (
      tester,
    ) async {
      // Rule: APP-07.
      // Arrange
      // Act
      await _openDefeat(tester);

      // Assert
      expect(find.text('Score: 141'), findsOneWidget);
    });

    testWidgets('should_start_again_when_play_again_is_pressed', (
      tester,
    ) async {
      // Rule: APP-07.
      // Arrange
      var retries = 0;
      await _openDefeat(tester, onRetry: () => retries++);

      // Act
      await tester.tap(find.byKey(const Key('retry')));
      await tester.pumpAndSettle();

      // Assert
      expect(retries, 1);
    });

    testWidgets('should_return_to_the_first_screen_when_menu_is_pressed', (
      tester,
    ) async {
      // Rule: APP-07.
      // Arrange
      await _openDefeat(tester);

      // Act
      await tester.tap(find.byKey(const Key('menu')));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('First screen'), findsOneWidget);
    });
  });
}
