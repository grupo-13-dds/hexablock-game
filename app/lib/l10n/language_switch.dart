import 'package:adapters/presenters/settings/i_language_switch.dart';
import 'package:application/use_cases/app_language.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

/// The app's side of the language setting (APP-11): the locale every
/// screen's texts are shown in.
///
/// `main` creates it with the kept setting and the phone's languages, gives
/// [locale] to the app and to `LocalizedTexts`, and the switch to the
/// settings presenter, so choosing a language changes every text at once.
/// Following the phone, it picks the first of the phone's languages the app
/// has, and English when it has none of them.
final class LanguageSwitch implements ILanguageSwitch {
  /// Creates the switch showing [language], [phone] being the phone's
  /// languages in its order of preference.
  LanguageSwitch(AppLanguage language, {required List<Locale> phone})
    : _phone = phone,
      _locale = ValueNotifier(_localeOf(language, phone));

  final List<Locale> _phone;
  final ValueNotifier<Locale> _locale;

  /// The locale the texts are shown in, telling its listeners each change.
  ValueListenable<Locale> get locale => _locale;

  @override
  void apply(AppLanguage language) =>
      _locale.value = _localeOf(language, _phone);

  static const Locale _english = Locale('en');
  static const Locale _spanish = Locale('es');

  static Locale _localeOf(AppLanguage language, List<Locale> phone) =>
      switch (language) {
        AppLanguage.english => _english,
        AppLanguage.spanish => _spanish,
        AppLanguage.phone => _firstKnown(phone),
      };

  /// The first of [phone]'s languages the app has texts in; English when
  /// none is.
  static Locale _firstKnown(List<Locale> phone) {
    for (final locale in phone) {
      for (final known in AppLocalizations.supportedLocales) {
        if (known.languageCode == locale.languageCode) return known;
      }
    }
    return _english;
  }
}
