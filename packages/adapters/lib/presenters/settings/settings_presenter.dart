import 'package:application/i_use_case.dart';
import 'package:application/use_cases/app_settings.dart';
import 'package:application/use_cases/current_settings_request.dart';

import '../i_audio_facade.dart';
import 'i_effects_switch.dart';
import 'i_settings_view.dart';
import 'settings_view_model.dart';

/// Shows the app's settings and changes them for the player.
///
/// The presenter of the settings pop-up: it reads and keeps the settings
/// through the use cases `main` gives it, never the repository, and applies
/// a change at once, so muting is heard (APP-10) and the visual effects
/// turn on or off before the pop-up closes.
final class SettingsPresenter {
  /// Creates the presenter reading with [_load], keeping with [_save],
  /// muting [_audio], switching the visual effects with [_effects] and
  /// showing on [_view].
  SettingsPresenter(
    this._load,
    this._save,
    this._audio,
    this._effects,
    this._view,
  );

  final IUseCase<CurrentSettingsRequest, AppSettings> _load;
  final IUseCase<AppSettings, AppSettings> _save;
  final IAudioFacade _audio;
  final IEffectsSwitch _effects;
  final ISettingsView _view;

  /// Reads the settings and shows them.
  Future<void> refresh() async =>
      _show(await _load.execute(const CurrentSettingsRequest()));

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
    _show(saved);
  }

  /// Keeps the visual [effects] on or off, applies them to the look and
  /// shows the settings kept.
  Future<void> setEffects({required bool effects}) async {
    final kept = await _load.execute(const CurrentSettingsRequest());
    final saved = await _save.execute(kept.withEffects(effects: effects));
    _effects.apply(on: saved.effects);
    _show(saved);
  }

  void _show(AppSettings settings) => _view.show(
    SettingsViewModel(muted: settings.muted, effects: settings.effects),
  );
}
