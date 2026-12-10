import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/theme/game_theme.dart';
import 'package:hexablock/widgets/victory_overlay.dart';

/// A look with its effects off, so the confetti and the rays stand still
/// and `pumpAndSettle` ends.
final GameTheme _still = GameTheme.neonArcade.withEffects(ValueNotifier(false));

/// Opens a first screen, then a match screen on top of it showing the
/// victory pop-up; [onAction] is what "New game" calls.
Future<void> _openVictory(
  WidgetTester tester, {
  VoidCallback onAction = _nothing,
  List<Widget> extraActions = const [],
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => Scaffold(
                body: VictoryOverlay(
                  look: _still,
                  title: 'You win!',
                  result: const Text('Score: 2048'),
                  actionLabel: 'New game',
                  onAction: onAction,
                  extraActions: extraActions,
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
  group('VictoryOverlay', () {
    testWidgets('should_show_the_result_when_the_match_is_won', (tester) async {
      // Rule: APP-07.
      // Arrange
      // Act
      await _openVictory(tester);

      // Assert
      expect(find.text('Score: 2048'), findsOneWidget);
    });

    testWidgets('should_show_the_extra_action_when_a_game_offers_one', (
      tester,
    ) async {
      // Rule: APP-07.
      // Arrange
      // Act
      await _openVictory(
        tester,
        extraActions: const [Text('Keep playing', key: Key('extra'))],
      );

      // Assert
      expect(find.byKey(const Key('extra')), findsOneWidget);
    });

    testWidgets('should_start_a_new_game_when_new_game_is_pressed', (
      tester,
    ) async {
      // Rule: APP-07.
      // Arrange
      var newGames = 0;
      await _openVictory(tester, onAction: () => newGames++);

      // Act
      await tester.tap(find.text('New game'));
      await tester.pumpAndSettle();

      // Assert
      expect(newGames, 1);
    });

    testWidgets('should_return_to_the_first_screen_when_menu_is_pressed', (
      tester,
    ) async {
      // Rule: APP-07.
      // Arrange
      await _openVictory(tester);

      // Act
      await tester.tap(find.byKey(const Key('menu')));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('First screen'), findsOneWidget);
    });

    testWidgets('should_drop_the_confetti_when_the_effects_are_on', (
      tester,
    ) async {
      // Rule: APP-07.
      // Arrange
      final look = GameTheme.neonArcade.withEffects(ValueNotifier(true));

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VictoryOverlay(
              look: look,
              title: 'You win!',
              result: const SizedBox.shrink(),
              actionLabel: 'New game',
              onAction: _nothing,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 2));

      // Assert
      expect(tester.hasRunningAnimations, isTrue);
    });
  });
}
