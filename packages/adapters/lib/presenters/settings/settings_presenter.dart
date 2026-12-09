import 'package:application/i_use_case.dart';
import 'package:application/use_cases/app_settings.dart';
import 'package:application/use_cases/current_settings_request.dart';

import '../i_audio_facade.dart';
import 'i_effects_switch.dart';
import 'i_gesture_help_switch.dart';
import 'i_language_switch.dart';
import 'i_settings_view.dart';
import 'language_view.dart';
import 'settings_view_model.dart';

/// Shows the app's settings and changes them for the player.
///
/// The presenter of the settings screen: it reads and keeps the settings
/// through the use cases `main` gives it, never the repository, and applies
/// a change at once, so muting the music or the sounds is heard (APP-10),
/// the visual effects turn on or off before the screen closes, and the next
/// match opened shows the gesture help or not, and the texts change
/// language at once.
final class SettingsPresenter {
  /// Creates the presenter reading with [_load], keeping with [_save],
  /// muting [_audio], switching the visual effects with [_effects], the
  /// gesture help with [_gestureHelp] and the language with [_language],
  /// and showing on [_view].
  SettingsPresenter(
    this._load,
    this._save,
    this._audio,
    this._effects,
    this._gestureHelp,
    this._language,
    this._view,
  );

  final IUseCase<CurrentSettingsRequest, AppSettings> _load;
  final IUseCase<AppSettings, AppSettings> _save;
  final IAudioFacade _audio;
  final IEffectsSwitch _effects;
  final IGestureHelpSwitch _gestureHelp;
  final ILanguageSwitch _language;
  final ISettingsView _view;

  /// The last change asked for; the next one waits for it, so two quick
  /// taps never read the same settings and save over each other.
  Future<void> _lastChange = Future<void>.value();

  /// Reads the settings and shows them.
  Future<void> refresh() async =>
      _show(await _load.execute(const CurrentSettingsRequest()));

  /// Keeps the music [muted] or not, applies it to the audio and shows the
  /// settings kept.
  Future<void> setMusicMuted({required bool muted}) => _inTurn(() async {
    final kept = await _load.execute(const CurrentSettingsRequest());
    final saved = await _save.execute(kept.withMusicMuted(muted: muted));
    if (saved.musicMuted) {
      _audio.muteMusic();
    } else {
      _audio.unmuteMusic();
    }
    _show(saved);
  });

  /// Keeps the sound effects [muted] or not, applies it to the audio and
  /// shows the settings kept.
  Future<void> setSoundsMuted({required bool muted}) => _inTurn(() async {
    final kept = await _load.execute(const CurrentSettingsRequest());
    final saved = await _save.execute(kept.withSoundsMuted(muted: muted));
    if (saved.soundsMuted) {
      _audio.muteSounds();
    } else {
      _audio.unmuteSounds();
    }
    _show(saved);
  });

  /// Keeps the visual [effects] on or off, applies them to the look and
  /// shows the settings kept.
  Future<void> setEffects({required bool effects}) => _inTurn(() async {
    final kept = await _load.execute(const CurrentSettingsRequest());
    final saved = await _save.execute(kept.withEffects(effects: effects));
    _effects.apply(on: saved.effects);
    _show(saved);
  });

  /// Keeps the [gestureHelp] on or off, applies it to the matches and
  /// shows the settings kept.
  Future<void> setGestureHelp({required bool gestureHelp}) => _inTurn(() async {
    final kept = await _load.execute(const CurrentSettingsRequest());
    final saved = await _save.execute(
      kept.withGestureHelp(gestureHelp: gestureHelp),
    );
    _gestureHelp.apply(on: saved.gestureHelp);
    _show(saved);
  });

  /// Keeps the texts in [language], applies it to the app and shows the
  /// settings kept.
  Future<void> setLanguage(LanguageView language) => _inTurn(() async {
    final kept = await _load.execute(const CurrentSettingsRequest());
    final saved = await _save.execute(
      kept.withLanguage(language: language.setting),
    );
    _language.apply(LanguageView.of(saved.language));
    _show(saved);
  });

  /// Runs [change] once every change asked for before it has ended, even
  /// one that failed.
  Future<void> _inTurn(Future<void> Function() change) {
    final next = _lastChange.then(
      (_) => change(),
      onError: (Object _) => change(),
    );
    _lastChange = next;
    return next;
  }

  void _show(AppSettings settings) => _view.show(
    SettingsViewModel(
      musicMuted: settings.musicMuted,
      soundsMuted: settings.soundsMuted,
      effects: settings.effects,
      gestureHelp: settings.gestureHelp,
      language: LanguageView.of(settings.language),
    ),
  );
}
