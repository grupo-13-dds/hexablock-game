import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/l10n/app_localizations.dart';
import 'package:hexablock/widgets/pause_overlay.dart';

void main() {
  group('Spanish texts', () {
    testWidgets(
      'should_show_the_pause_in_spanish_when_the_app_speaks_spanish',
      (tester) async {
        // Rule: APP-11.
        // Arrange
        final overlay = MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: PauseOverlay(
              onResume: () {},
              onRestart: () {},
              onMenu: () {},
            ),
          ),
        );

        // Act
        await tester.pumpWidget(overlay);
        await tester.pump();

        // Assert
        expect(
          [
            find.text('En pausa'),
            find.text('Continuar'),
          ].map((text) => text.evaluate().length),
          [1, 1],
        );
      },
    );
  });
}
