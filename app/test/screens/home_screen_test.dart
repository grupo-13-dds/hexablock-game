import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/screens/home_screen.dart';
import 'package:hexablock/widgets/game_entry.dart';

Future<void> _openHome(WidgetTester tester) => tester.pumpWidget(
  MaterialApp(
    home: HomeScreen(
      games: [
        GameEntry(
          title: 'Hexa Lines',
          open: (context) => const Text('Lines opened'),
        ),
      ],
      comingSoon: const ['Hexa Fit'],
    ),
  ),
);

void main() {
  group('HomeScreen', () {
    testWidgets('should_show_the_suite_name_and_every_game_when_it_opens', (
      tester,
    ) async {
      // Arrange
      // Act
      await _openHome(tester);

      // Assert
      expect(
        [
          find.text('HexaBlock Suite'),
          find.text('Hexa Lines'),
          find.text('Hexa Fit'),
          find.text('Coming soon'),
        ].every((finder) => finder.evaluate().length == 1),
        isTrue,
      );
    });

    testWidgets('should_show_the_games_in_a_carousel_when_it_opens', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      // Act
      await _openHome(tester);

      // Assert
      expect(
        ['Hexa Lines', 'Hexa Fit'].every(
          (title) =>
              find
                  .descendant(
                    of: find.byType(CarouselView),
                    matching: find.text(title),
                  )
                  .evaluate()
                  .length ==
              1,
        ),
        isTrue,
      );
    });

    testWidgets(
      'should_draw_each_game_card_apart_from_the_page_when_it_opens',
      (tester) async {
        // Rule: APP-01.
        // Arrange
        await _openHome(tester);

        // Act
        final card = tester.widget<Material>(
          find
              .ancestor(
                of: find.text('Hexa Lines'),
                matching: find.byType(Material),
              )
              .first,
        );

        // Assert
        expect(
          card.color,
          isNot(
            Theme.of(
              tester.element(find.text('Hexa Lines')),
            ).scaffoldBackgroundColor,
          ),
        );
      },
    );

    testWidgets('should_grey_out_the_title_when_a_game_is_coming_soon', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      await _openHome(tester);

      // Act
      final title = tester.widget<RichText>(
        find.descendant(
          of: find.text('Hexa Fit'),
          matching: find.byType(RichText),
        ),
      );

      // Assert
      expect(
        title.text.style,
        isA<TextStyle>().having(
          (style) => style.color,
          'color',
          Theme.of(tester.element(find.text('Hexa Fit'))).disabledColor,
        ),
      );
    });

    testWidgets('should_open_the_game_when_its_entry_is_tapped', (
      tester,
    ) async {
      // Arrange
      await _openHome(tester);

      // Act
      await tester.tap(find.text('Hexa Lines'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Lines opened'), findsOneWidget);
    });

    testWidgets('should_stay_on_the_menu_when_a_coming_soon_game_is_tapped', (
      tester,
    ) async {
      // Arrange
      await _openHome(tester);

      // Act
      await tester.tap(find.text('Hexa Fit'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('HexaBlock Suite'), findsOneWidget);
    });

    testWidgets('should_disable_settings_when_there_are_none_yet', (
      tester,
    ) async {
      // Arrange
      await _openHome(tester);

      // Act
      final settings = tester.widget<IconButton>(
        find.byKey(const Key('settings')),
      );

      // Assert
      expect(settings.onPressed, isNull);
    });
  });
}
