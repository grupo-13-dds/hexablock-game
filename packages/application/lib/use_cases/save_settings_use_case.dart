import '../i_use_case.dart';
import '../ports/i_settings_repository.dart';
import 'app_settings.dart';

/// Keeps the app's settings on the device and gives back what was kept.
final class SaveSettingsUseCase implements IUseCase<AppSettings, AppSettings> {
  /// Creates the use case that keeps settings in [_repository].
  SaveSettingsUseCase(this._repository);

  final ISettingsRepository _repository;

  @override
  Future<AppSettings> execute(AppSettings input) async {
    await _repository.save(input);
    return input;
  }
}
