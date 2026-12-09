import 'package:application/use_cases/app_language.dart';

/// The language of the app's texts, as the settings screen and the app's
/// language switch see it (APP-11).
///
/// They work with it instead of the application's `AppLanguage`, so the
/// app's screens and widgets name no application type, as `PhaseView` does
/// for the domain's `MatchPhase`; [of] and [setting] map it to the setting
/// and back, in the presenter.
enum LanguageView {
  /// The phone's language, when the app has it; English otherwise.
  phone,

  /// English.
  english,

  /// Neutral Latin American Spanish, shown as "Español".
  spanish;

  /// How the settings screen shows the kept [language].
  static LanguageView of(AppLanguage language) => switch (language) {
    AppLanguage.phone => LanguageView.phone,
    AppLanguage.english => LanguageView.english,
    AppLanguage.spanish => LanguageView.spanish,
  };

  /// The setting this choice keeps.
  AppLanguage get setting => switch (this) {
    LanguageView.phone => AppLanguage.phone,
    LanguageView.english => AppLanguage.english,
    LanguageView.spanish => AppLanguage.spanish,
  };
}
