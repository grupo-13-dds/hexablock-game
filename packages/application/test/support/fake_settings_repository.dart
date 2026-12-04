import 'package:application/ports/i_settings_repository.dart';
import 'package:application/use_cases/app_settings.dart';

/// Keeps the settings in memory, starting from [kept].
final class FakeSettingsRepository implements ISettingsRepository {
  FakeSettingsRepository([this.kept = const AppSettings()]);

  AppSettings kept;

  @override
  Future<AppSettings> load() async => kept;

  @override
  Future<void> save(AppSettings settings) async => kept = settings;
}
