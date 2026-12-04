import 'package:application/i_use_case.dart';
import 'package:application/use_cases/app_settings.dart';
import 'package:application/use_cases/current_settings_request.dart';

import '../i_audio_facade.dart';
import 'i_settings_view.dart';
import 'settings_view_model.dart';

/// Shows the app's settings and changes them for the player.
///
/// The presenter of the settings pop-up behind the home screen's cogwheel:
/// it reads and keeps the settings through the use cases `main` gives it,
/// never the repository, and applies a change of the sound to the audio at
/// once, so muting is heard before the pop-up closes (APP-10).
final class SettingsPresenter {
  /// Creates the presenter reading with [_load], keeping with [_save],
  /// muting [_audio] and showing on [_view].
  SettingsPresenter(this._load, this._save, this._audio, this._view);

  final IUseCase<CurrentSettingsRequest, AppSettings> _load;
  final IUseCase<AppSettings, AppSettings> _save;
  final IAudioFacade _audio;
  final ISettingsView _view;

  /// Reads the settings and shows them.
  Future<void> refresh() async =>
      _show(muted: (await _load.execute(const CurrentSettingsRequest())).muted);

  /// Keeps the sound [muted] or not, applies it to the audio and shows the
  /// settings kept.
  Future<void> setMuted({required bool muted}) async {
    final kept = await _load.execute(const CurrentSettingsRequest());
    final saved = await _save.execute(kept.withMuted(muted: muted));
    if (saved.muted) {
      _audio.mute();
    } else {
      _audio.unmute();
    }
    _show(muted: saved.muted);
  }

  void _show({required bool muted}) =>
      _view.show(SettingsViewModel(muted: muted));
}
