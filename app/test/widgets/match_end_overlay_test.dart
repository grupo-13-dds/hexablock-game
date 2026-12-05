import 'package:adapters/presenters/phase_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/widgets/match_end_overlay.dart';

/// Shows the overlay of a match in [phase] over a button that counts taps.
Future<void> _openOver(
  WidgetTester tester,
  PhaseView phase,
  VoidCallback onTap,
) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: Stack(
        children: [
          Center(
            child: TextButton(
              key: const Key('under'),
              onPressed: onTap,
              child: const Text('Under'),
            ),
          ),
          Positioned.fill(
            child: MatchEndOverlay(
              phase: phase,
              victory: (_) =>
                  const ColoredBox(key: Key('victory'), color: Colors.black),
              defeat: (_) =>
                  const ColoredBox(key: Key('defeat'), color: Colors.black),
            ),
          ),
        ],
      ),
    ),
  ),
);

void main() {
  group('MatchEndOverlay', () {
    testWidgets('should_show_the_victory_when_the_match_is_won', (
      tester,
    ) async {
      // Rule: APP-07.
      // Arrange
      // Act
      await _openOver(tester, PhaseView.won, () {});

      // Assert
      expect(find.byKey(const Key('victory')), findsOneWidget);
    });

    testWidgets('should_show_the_defeat_when_the_match_is_lost', (
      tester,
    ) async {
      // Rule: APP-07.
      // Arrange
      // Act
      await _openOver(tester, PhaseView.lost, () {});

      // Assert
      expect(find.byKey(const Key('defeat')), findsOneWidget);
    });

    testWidgets('should_let_touches_reach_the_match_when_it_is_playing', (
      tester,
    ) async {
      // Rule: APP-07.
      // Arrange
      var taps = 0;
      await _openOver(tester, PhaseView.playing, () => taps++);

      // Act
      await tester.tap(find.byKey(const Key('under')));

      // Assert
      expect(taps, 1);
    });
  });
}
