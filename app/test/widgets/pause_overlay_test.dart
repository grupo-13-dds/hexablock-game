import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/widgets/pause_overlay.dart';

void main() {
  group('PauseOverlay', () {
    for (final choice in ['resume', 'restart', 'back-to-menu']) {
      testWidgets(
        'should_run_only_its_action_when_$choice is pressed'
            .replaceAll(' ', '_')
            .replaceAll('-', '_'),
        (tester) async {
          // Rule: TST-06.
          // Arrange
          final picked = <String>[];
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: PauseOverlay(
                  onResume: () => picked.add('resume'),
                  onRestart: () => picked.add('restart'),
                  onMenu: () => picked.add('back-to-menu'),
                ),
              ),
            ),
          );

          // Act
          await tester.tap(find.byKey(Key(choice)));
          await tester.pump();

          // Assert
          expect(picked, [choice]);
        },
      );
    }
  });
}
