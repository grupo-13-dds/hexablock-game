import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/theme/game_theme.dart';
import 'package:hexablock/widgets/match_scaffold.dart';

void main() {
  group('MatchScaffold', () {
    testWidgets('should_leave_the_game_when_the_back_arrow_is_pressed', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange: a game opened over the menu.
      final look = GameTheme.neonArcade.withEffects(ValueNotifier(false));
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => MatchScaffold(
                    look: look,
                    title: 'Hexa Lines',
                    body: const SizedBox(),
                  ),
                ),
              ),
              child: const Text('Menu'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.byKey(const Key('back')));
      await tester.pumpAndSettle();

      // Assert
      expect(
        [
          find.text('Hexa Lines').evaluate().length,
          find.text('Menu').evaluate().length,
        ],
        [0, 1],
      );
    });
  });
}
