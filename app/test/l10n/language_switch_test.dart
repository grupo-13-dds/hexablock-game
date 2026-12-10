import 'package:adapters/presenters/settings/language_view.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/l10n/language_switch.dart';

void main() {
  group('LanguageSwitch', () {
    test(
      'should_speak_spanish_when_the_phone_prefers_a_latin_american_spanish',
      () {
        // Rule: APP-11.
        // Arrange
        final language = LanguageSwitch(
          LanguageView.phone,
          phone: const [Locale('fr'), Locale('es', 'MX'), Locale('en')],
        );

        // Act
        final shown = language.locale.value;

        // Assert
        expect(shown, const Locale('es'));
      },
    );

    test('should_speak_english_when_the_phone_has_no_known_language', () {
      // Rule: APP-11.
      // Arrange
      final language = LanguageSwitch(
        LanguageView.phone,
        phone: const [Locale('fr'), Locale('de')],
      );

      // Act
      final shown = language.locale.value;

      // Assert
      expect(shown, const Locale('en'));
    });

    test('should_follow_the_phone_when_its_language_changes_while_running', () {
      // Rule: APP-11.
      // Arrange
      final language = LanguageSwitch(
        LanguageView.phone,
        phone: const [Locale('en')],
      );

      // Act
      language.didChangeLocales(const [Locale('es', 'AR')]);

      // Assert
      expect(language.locale.value, const Locale('es'));
    });
  });
}
