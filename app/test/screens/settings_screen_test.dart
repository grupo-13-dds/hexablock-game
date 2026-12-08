import 'package:adapters/presenters/settings/i_effects_switch.dart';
import 'package:adapters/presenters/settings/i_gesture_help_switch.dart';
import 'package:adapters/presenters/settings/settings_presenter.dart';
import 'package:adapters/presenters/silent_audio.dart';
import 'package:application/i_use_case.dart';
import 'package:application/use_cases/app_settings.dart';
import 'package:application/use_cases/current_settings_request.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/screens/settings_screen.dart';
import 'package:hexablock/theme/game_theme.dart';
import 'package:hexablock/widgets/neon_switch.dart';

/// A look whose visual effects are off, so the floor stands still.
final GameTheme _still = GameTheme.neonArcade.withEffects(ValueNotifier(false));

/// Opens the settings screen over [store], switching the effects with
/// [effects] and the gesture help with [gestureHelp], and lets its panels
/// rise in.
Future<void> _open(
  WidgetTester tester,
  _FakeSettingsStore store, {
  IEffectsSwitch effects = const _FakeIgnoredSwitch(),
  IGestureHelpSwitch gestureHelp = const _FakeIgnoredSwitch(),
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: SettingsScreen(
        look: _still,
        presenterFor: (view) => SettingsPresenter(
          store.load,
          store.save,
          const SilentAudio(),
          effects,
          gestureHelp,
          view,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

/// The switch inside the row keyed [key].
NeonSwitch _switchOf(WidgetTester tester, String key) =>
    tester.widget<NeonSwitch>(
      find.descendant(
        of: find.byKey(Key(key)),
        matching: find.byType(NeonSwitch),
      ),
    );

void main() {
  group('SettingsScreen', () {
    testWidgets('should_keep_the_music_muted_when_the_toggle_is_turned_off', (
      tester,
    ) async {
      // Rule: APP-10.
      // Arrange
      final store = _FakeSettingsStore();
      await _open(tester, store);

      // Act
      await tester.tap(find.byKey(const Key('music')));
      await tester.pump();

      // Assert
      expect(
        [
          store.kept.musicMuted,
          store.kept.soundsMuted,
          _switchOf(tester, 'music').value,
        ],
        [true, false, false],
      );
    });

    testWidgets('should_keep_the_sounds_muted_when_the_toggle_is_turned_off', (
      tester,
    ) async {
      // Rule: APP-10.
      // Arrange
      final store = _FakeSettingsStore();
      await _open(tester, store);

      // Act
      await tester.tap(find.byKey(const Key('sounds')));
      await tester.pump();

      // Assert
      expect(
        [
          store.kept.soundsMuted,
          store.kept.musicMuted,
          _switchOf(tester, 'sounds').value,
        ],
        [true, false, false],
      );
    });

    testWidgets('should_save_effects_off_when_switch_is_turned_off', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      final store = _FakeSettingsStore();
      final effects = _FakeRecordingSwitch();
      await _open(tester, store, effects: effects);

      // Act
      await tester.tap(find.byKey(const Key('effects')));
      await tester.pump();

      // Assert
      expect(
        [
          store.kept.effects,
          effects.applied,
          _switchOf(tester, 'effects').value,
        ],
        [
          false,
          [false],
          false,
        ],
      );
    });

    testWidgets('should_save_gesture_help_off_when_switch_is_turned_off', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      final store = _FakeSettingsStore();
      final gestureHelp = _FakeRecordingSwitch();
      await _open(tester, store, gestureHelp: gestureHelp);

      // Act
      await tester.tap(find.byKey(const Key('gesture-help')));
      await tester.pump();

      // Assert
      expect(
        [
          store.kept.gestureHelp,
          gestureHelp.applied,
          _switchOf(tester, 'gesture-help').value,
        ],
        [
          false,
          [false],
          false,
        ],
      );
    });

    testWidgets('should_show_the_kept_settings_when_settings_open', (
      tester,
    ) async {
      // Rule: APP-10.
      // Arrange
      final store = _FakeSettingsStore()
        ..kept = const AppSettings(
          musicMuted: true,
          soundsMuted: true,
          effects: false,
          gestureHelp: false,
        );

      // Act
      await _open(tester, store);

      // Assert
      expect(
        [
          for (final key in ['music', 'sounds', 'effects', 'gesture-help'])
            _switchOf(tester, key).value,
        ],
        [false, false, false, false],
      );
    });

    testWidgets(
      'should_credit_the_sounds_the_look_and_the_font_when_settings_open',
      (tester) async {
        // Rule: APP-10.
        // Arrange
        final store = _FakeSettingsStore();

        // Act
        await _open(tester, store);

        // Assert
        expect(
          [
            find.textContaining('Sounds'),
            find.textContaining('Block Blast'),
            find.textContaining('Fredoka'),
            find.byKey(const Key('licenses')),
          ].map((credit) => credit.evaluate().length),
          [1, 1, 1, 1],
        );
      },
    );

    testWidgets('should_keep_english_picked_when_spanish_is_tapped', (
      tester,
    ) async {
      // Rule: APP-11.
      // Arrange
      final store = _FakeSettingsStore();
      await _open(tester, store);

      // Act
      await tester.tap(find.byKey(const Key('language-Español')));
      await tester.pump();

      // Assert
      final english = tester.widget<Semantics>(
        find
            .ancestor(
              of: find.byKey(const Key('language-English')),
              matching: find.byType(Semantics),
            )
            .first,
      );
      expect(
        [english.properties.checked, english.properties.enabled],
        [true, false],
      );
    });
  });
}

/// A switch that records each time it is applied.
final class _FakeRecordingSwitch implements IEffectsSwitch, IGestureHelpSwitch {
  final List<bool> applied = [];

  @override
  void apply({required bool on}) => applied.add(on);
}

/// A switch whose changes go nowhere.
final class _FakeIgnoredSwitch implements IEffectsSwitch, IGestureHelpSwitch {
  const _FakeIgnoredSwitch();

  @override
  void apply({required bool on}) {}
}

/// The setting kept in memory, behind the load and save use cases.
final class _FakeSettingsStore {
  AppSettings kept = const AppSettings();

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
