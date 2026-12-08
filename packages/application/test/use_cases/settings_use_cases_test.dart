import 'package:application/use_cases/app_settings.dart';
import 'package:application/use_cases/current_settings_request.dart';
import 'package:application/use_cases/load_settings_use_case.dart';
import 'package:application/use_cases/save_settings_use_case.dart';
import 'package:domain/shared/game_id.dart';
import 'package:test/test.dart';

import '../support/fake_settings_repository.dart';

void main() {
  group('LoadSettingsUseCase', () {
    test('should_give_the_kept_settings_when_loaded', () async {
      // Rule: APP-10.
      // Arrange
      final repository = FakeSettingsRepository(const AppSettings(muted: true));

      // Act
      final settings = await LoadSettingsUseCase(
        repository,
      ).execute(const CurrentSettingsRequest());

      // Assert
      expect(settings.muted, isTrue);
    });
  });

  group('SaveSettingsUseCase', () {
    test('should_keep_the_settings_when_saved', () async {
      // Rule: APP-10.
      // Arrange
      final repository = FakeSettingsRepository();

      // Act
      final saved = await SaveSettingsUseCase(
        repository,
      ).execute(const AppSettings().withMuted(muted: true));

      // Assert
      expect(saved.muted, isTrue);
      expect(repository.kept.muted, isTrue);
    });
  });

  group('AppSettings', () {
    test('should_default_to_effects_on_when_settings_are_new', () {
      // Rule: APP-01.
      // Arrange
      const settings = AppSettings();

      // Act
      final effects = settings.effects;

      // Assert
      expect(effects, isTrue);
    });

    test('should_keep_effects_when_muted_changes', () {
      // Rule: APP-01.
      // Arrange
      const settings = AppSettings(effects: false);

      // Act
      final changed = settings
          .withMuted(muted: true)
          .withFeatured(featured: const GameId('merge'));

      // Assert
      expect(changed.effects, isFalse);
    });

    test('should_default_to_gesture_help_on_when_settings_are_new', () {
      // Rule: APP-01.
      // Arrange
      const settings = AppSettings();

      // Act
      final gestureHelp = settings.gestureHelp;

      // Assert
      expect(gestureHelp, isTrue);
    });

    test('should_keep_gesture_help_when_other_settings_change', () {
      // Rule: APP-01.
      // Arrange
      const settings = AppSettings(gestureHelp: false);

      // Act
      final changed = settings
          .withMuted(muted: true)
          .withFeatured(featured: const GameId('merge'))
          .withEffects(effects: false);

      // Assert
      expect(changed.gestureHelp, isFalse);
    });

    test('should_keep_the_other_settings_when_gesture_help_changes', () {
      // Rule: APP-01.
      // Arrange
      const settings = AppSettings(
        muted: true,
        featured: GameId('fit'),
        effects: false,
      );

      // Act
      final changed = settings.withGestureHelp(gestureHelp: false);

      // Assert
      expect(
        [changed.muted, changed.featured, changed.effects, changed.gestureHelp],
        [true, const GameId('fit'), false, false],
      );
    });
  });
}
