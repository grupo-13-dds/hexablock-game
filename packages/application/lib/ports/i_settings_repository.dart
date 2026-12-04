import '../use_cases/app_settings.dart';

/// Where the app's settings are kept, so they outlive the app.
///
/// A port of the application layer: the adapters implement it (a JSON file
/// on the device), and the settings use cases depend only on it.
abstract interface class ISettingsRepository {
  /// The settings kept, or the defaults when none were kept or they cannot
  /// be read.
  Future<AppSettings> load();

  /// Keeps [settings] in place of the ones kept.
  Future<void> save(AppSettings settings);
}
