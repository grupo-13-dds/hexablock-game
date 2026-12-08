import 'package:adapters/presenters/i_audio_facade.dart';
import 'package:adapters/presenters/music_track.dart';
import 'package:adapters/presenters/settings/i_effects_switch.dart';
import 'package:adapters/presenters/settings/i_gesture_help_switch.dart';
import 'package:adapters/presenters/settings/i_settings_view.dart';
import 'package:adapters/presenters/settings/settings_presenter.dart';
import 'package:adapters/presenters/settings/settings_view_model.dart';
import 'package:adapters/presenters/silent_audio.dart';
import 'package:adapters/presenters/sound_cue.dart';
import 'package:application/i_use_case.dart';
import 'package:application/use_cases/app_settings.dart';
import 'package:application/use_cases/current_settings_request.dart';
import 'package:test/test.dart';

void main() {
  group('SettingsPresenter', () {
    test('should_show_the_kept_settings_when_refreshed', () async {
      // Rule: APP-10.
      // Arrange
      final store = _FakeSettingsStore(const AppSettings(muted: true));
      final view = _FakeSettingsView();
      final presenter = SettingsPresenter(
        store.load,
        store.save,
        const SilentAudio(),
        _FakeEffectsSwitch(),
        _FakeGestureHelpSwitch(),
        view,
      );

      // Act
      await presenter.refresh();

      // Assert
      expect(view.shown.single.muted, isTrue);
    });

    test('should_keep_and_apply_the_sound_when_it_is_toggled', () async {
      // Rule: APP-10.
      // Arrange
      final store = _FakeSettingsStore(const AppSettings());
      final audio = _FakeMuteAudio();
      final view = _FakeSettingsView();
      final presenter = SettingsPresenter(
        store.load,
        store.save,
        audio,
        _FakeEffectsSwitch(),
        _FakeGestureHelpSwitch(),
        view,
      );

      // Act
      await presenter.setMuted(muted: true);
      await presenter.setMuted(muted: false);

      // Assert
      expect(store.kept.muted, isFalse);
      expect(audio.log, ['mute', 'unmute']);
      expect([for (final shown in view.shown) shown.muted], [true, false]);
    });

    test('should_apply_effects_off_when_player_turns_them_off', () async {
      // Rule: APP-01.
      // Arrange
      final store = _FakeSettingsStore(const AppSettings(muted: true));
      final effects = _FakeEffectsSwitch();
      final view = _FakeSettingsView();
      final presenter = SettingsPresenter(
        store.load,
        store.save,
        const SilentAudio(),
        effects,
        _FakeGestureHelpSwitch(),
        view,
      );

      // Act
      await presenter.setEffects(effects: false);

      // Assert
      expect(store.kept.effects, isFalse);
      expect(store.kept.muted, isTrue);
      expect(effects.applied, [false]);
      expect(view.shown.single.effects, isFalse);
    });

    test('should_apply_gesture_help_off_when_player_turns_it_off', () async {
      // Rule: APP-01.
      // Arrange
      final store = _FakeSettingsStore(const AppSettings(effects: false));
      final gestureHelp = _FakeGestureHelpSwitch();
      final view = _FakeSettingsView();
      final presenter = SettingsPresenter(
        store.load,
        store.save,
        const SilentAudio(),
        _FakeEffectsSwitch(),
        gestureHelp,
        view,
      );

      // Act
      await presenter.setGestureHelp(gestureHelp: false);

      // Assert
      expect(
        [
          store.kept.gestureHelp,
          store.kept.effects,
          gestureHelp.applied,
          view.shown.single.gestureHelp,
        ],
        [
          false,
          false,
          [false],
          false,
        ],
      );
    });

    test(
      'should_keep_both_changes_when_two_switches_are_tapped_at_once',
      () async {
        // Rule: APP-10.
        // Arrange
        final store = _FakeSettingsStore(const AppSettings());
        final presenter = SettingsPresenter(
          store.load,
          store.save,
          const SilentAudio(),
          _FakeEffectsSwitch(),
          _FakeGestureHelpSwitch(),
          _FakeSettingsView(),
        );

        // Act
        await Future.wait([
          presenter.setMuted(muted: true),
          presenter.setEffects(effects: false),
        ]);

        // Assert
        expect([store.kept.muted, store.kept.effects], [true, false]);
      },
    );
  });
}

/// Keeps the settings in memory, behind the load and save use cases.
final class _FakeSettingsStore {
  _FakeSettingsStore(this.kept);

  AppSettings kept;

  late final IUseCase<CurrentSettingsRequest, AppSettings> load = _FakeLoad(
    this,
  );
  late final IUseCase<AppSettings, AppSettings> save = _FakeSave(this);
}

/// Reads the store's settings.
final class _FakeLoad implements IUseCase<CurrentSettingsRequest, AppSettings> {
  _FakeLoad(this._store);

  final _FakeSettingsStore _store;

  @override
  Future<AppSettings> execute(CurrentSettingsRequest input) async =>
      _store.kept;
}

/// Writes the store's settings.
final class _FakeSave implements IUseCase<AppSettings, AppSettings> {
  _FakeSave(this._store);

  final _FakeSettingsStore _store;

  @override
  Future<AppSettings> execute(AppSettings input) async => _store.kept = input;
}

/// Records each settings view model it is shown.
final class _FakeSettingsView implements ISettingsView {
  final List<SettingsViewModel> shown = [];

  @override
  void show(SettingsViewModel viewModel) => shown.add(viewModel);
}

/// Records each time the visual effects are switched.
final class _FakeEffectsSwitch implements IEffectsSwitch {
  final List<bool> applied = [];

  @override
  void apply({required bool on}) => applied.add(on);
}

/// Records each time the gesture help is switched.
final class _FakeGestureHelpSwitch implements IGestureHelpSwitch {
  final List<bool> applied = [];

  @override
  void apply({required bool on}) => applied.add(on);
}

/// Audio that records each mute and unmute, and plays nothing.
final class _FakeMuteAudio implements IAudioFacade {
  final List<String> log = [];

  @override
  void mute() => log.add('mute');

  @override
  void unmute() => log.add('unmute');

  @override
  void play(SoundCue cue) {}

  @override
  void afterBeats(SoundCue cue) {}

  @override
  void beatsOver() {}

  @override
  void playMusic(MusicTrack track) {}

  @override
  void lowerMusic(MusicTrack track) {}

  @override
  void raiseMusic(MusicTrack track) {}
}
