/// The language the player chose for the app's texts (APP-11).
///
/// [phone] follows the phone: the first of the phone's languages the app
/// has, English when it has none of them. The others pin one language
/// whatever the phone says.
enum AppLanguage {
  /// The phone's language, when the app has it; English otherwise.
  phone,

  /// English.
  english,

  /// Neutral Latin American Spanish, shown as "Español".
  spanish,
}
