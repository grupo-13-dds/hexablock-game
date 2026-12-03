import '../i_use_case.dart';
import '../ports/i_settings_repository.dart';
import 'app_settings.dart';
import 'current_settings_request.dart';

/// Reads the app's settings kept on the device.
final class LoadSettingsUseCase
    implements IUseCase<CurrentSettingsRequest, AppSettings> {
  /// Creates the use case that reads from [_repository].
  LoadSettingsUseCase(this._repository);

  final ISettingsRepository _repository;

  @override
  Future<AppSettings> execute(CurrentSettingsRequest input) =>
      _repository.load();
}
