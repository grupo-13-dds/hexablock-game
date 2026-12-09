import 'dart:async';

import 'package:adapters/presenters/cell_key.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/l10n/app_localizations.dart';
import 'package:hexablock/widgets/board_motion_player.dart';

void main() {
  group('BoardMotionPlayer', () {
    testWidgets(
      'should_finish_the_celebration_after_four_motions_when_a_target_is_reached',
      (tester) async {
        // Rule: MRG-08.
        // Arrange
        final player = BoardMotionPlayer(
          const TestVSync(),
          empty: Colors.black,
          effects: ValueNotifier(true),
          texts: () => lookupAppLocalizations(const Locale('en')),
          length: const Duration(milliseconds: 100),
        );
        addTearDown(player.dispose);
        var done = false;

        // Act
        unawaited(
          player
              .celebrate(const CellKey(HexCoord.origin), '2048!')
              .then((_) => done = true),
        );
        // The first frame starts the motion's clock.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        final doneEarly = done;
        await tester.pump(const Duration(milliseconds: 100));

        // Assert
        expect([doneEarly, done], [false, true]);
      },
    );
  });
}
