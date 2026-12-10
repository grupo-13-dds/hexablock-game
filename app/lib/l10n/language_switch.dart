import 'package:adapters/presenters/settings/i_language_switch.dart';
import 'package:adapters/presenters/settings/language_view.dart';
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
/// has, and English when it has none of them; it watches the phone as an
/// observer of the binding, so a change of the phone's languages while the
/// app runs is followed too.
final class LanguageSwitch
    with WidgetsBindingObserver
    implements ILanguageSwitch {
  /// Creates the switch showing [language], [phone] being the phone's
  /// languages in its order of preference.
  LanguageSwitch(LanguageView language, {required List<Locale> phone})
    : _language = language,
      _phone = phone,
      _locale = ValueNotifier(_localeOf(language, phone));

  LanguageView _language;
  List<Locale> _phone;
  final ValueNotifier<Locale> _locale;

  /// The locale the texts are shown in, telling its listeners each change.
  ValueListenable<Locale> get locale => _locale;

  @override
  void apply(LanguageView language) {
    _language = language;
    _locale.value = _localeOf(language, _phone);
  }

  /// The phone's languages changed: they are kept, and shown at once when
  /// the app follows the phone. Flutter gives no list when it has none.
  @override
  void didChangeLocales(List<Locale>? locales) {
    _phone = locales ?? const [];
    apply(_language);
  }

  static const Locale _english = Locale('en');
  static const Locale _spanish = Locale('es');

  static Locale _localeOf(LanguageView language, List<Locale> phone) =>
      switch (language) {
        LanguageView.english => _english,
        LanguageView.spanish => _spanish,
        LanguageView.phone => _firstKnown(phone),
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
