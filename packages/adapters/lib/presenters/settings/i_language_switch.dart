import 'package:application/use_cases/app_language.dart';

/// Where the settings change the language of the app's texts (APP-11).
///
/// An output port of the settings presenter, as `IEffectsSwitch` is for the
/// visual effects: the presenter says what the player chose and the app
/// shows its texts in that language at once.
abstract interface class ILanguageSwitch {
  /// Shows the app's texts in [language].
  void apply(AppLanguage language);
}
