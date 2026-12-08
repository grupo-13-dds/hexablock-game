import 'package:adapters/presenters/settings/i_effects_switch.dart';
import 'package:adapters/presenters/settings/settings_presenter.dart';
import 'package:adapters/presenters/silent_audio.dart';
import 'package:application/i_use_case.dart';
import 'package:application/use_cases/app_settings.dart';
import 'package:application/use_cases/current_settings_request.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/widgets/settings_dialog.dart';

void main() {
  group('SettingsDialog', () {
    testWidgets('should_keep_the_sound_muted_when_the_toggle_is_turned_off', (
      tester,
    ) async {
      // Rule: APP-10.
      // Arrange
      final store = _FakeSettingsStore();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SettingsDialog(
              presenterFor: (view) => SettingsPresenter(
                store.load,
                store.save,
                const SilentAudio(),
                _FakeEffectsSwitch(),
                view,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      // Act
      await tester.tap(find.byKey(const Key('sound')));
      await tester.pump();

      // Assert
      expect(store.kept.muted, isTrue);
      final toggle = tester.widget<SwitchListTile>(
        find.byKey(const Key('sound')),
      );
      expect(toggle.value, isFalse);
    });

    testWidgets('should_save_effects_off_when_switch_is_turned_off', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      final store = _FakeSettingsStore();
      final effects = _FakeEffectsSwitch();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SettingsDialog(
              presenterFor: (view) => SettingsPresenter(
                store.load,
                store.save,
                const SilentAudio(),
                effects,
                view,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      // Act
      await tester.tap(find.byKey(const Key('effects')));
      await tester.pump();

      // Assert
      final toggle = tester.widget<SwitchListTile>(
        find.byKey(const Key('effects')),
      );
      expect(
        [store.kept.effects, effects.applied, toggle.value],
        [
          false,
          [false],
          false,
        ],
      );
    });

    testWidgets(
      'should_credit_the_sounds_the_look_and_the_font_when_settings_open',
      (tester) async {
        // Rule: APP-10.
        // Arrange
        final store = _FakeSettingsStore();

        // Act
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SettingsDialog(
                presenterFor: (view) => SettingsPresenter(
                  store.load,
                  store.save,
                  const SilentAudio(),
                  _FakeEffectsSwitch(),
                  view,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        // Assert
        expect(
          [
            find.textContaining('Sounds'),
            find.textContaining('Block Blast'),
            find.textContaining('Fredoka'),
          ].map((credit) => credit.evaluate().length),
          [1, 1, 1],
        );
      },
    );

    testWidgets('should_show_the_language_greyed_out_when_settings_open', (
      tester,
    ) async {
      // Rule: APP-11.
      // Arrange
      final store = _FakeSettingsStore();

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SettingsDialog(
              presenterFor: (view) => SettingsPresenter(
                store.load,
                store.save,
                const SilentAudio(),
                _FakeEffectsSwitch(),
                view,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      // Assert
      final choice = tester.widget<DropdownButton<String>>(
        find.descendant(
          of: find.byKey(const Key('language')),
          matching: find.byType(DropdownButton<String>),
        ),
      );
      expect([choice.value, choice.onChanged], ['English', null]);
    });
  });
}

/// Records each time the visual effects are switched.
final class _FakeEffectsSwitch implements IEffectsSwitch {
  final List<bool> applied = [];

  @override
  void apply({required bool on}) => applied.add(on);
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
