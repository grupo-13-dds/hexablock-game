import 'dart:io';

import 'package:adapters/repositories/json_file_settings_repository.dart';
import 'package:application/use_cases/app_language.dart';
import 'package:application/use_cases/app_settings.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/optional.dart';
import 'package:test/test.dart';

void main() {
  group('JsonFileSettingsRepository', () {
    late Directory folder;
    late String path;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('hexablock_settings_');
      path = '${folder.path}${Platform.pathSeparator}settings.json';
    });

    tearDown(() => folder.delete(recursive: true));

    test('should_give_the_defaults_when_nothing_was_kept', () async {
      // Rule: APP-10.
      // Arrange
      final repository = JsonFileSettingsRepository(path);

      // Act
      final settings = await repository.load();

      // Assert
      expect([settings.musicMuted, settings.soundsMuted], [false, false]);
    });

    test('should_give_back_the_kept_settings_when_reopened', () async {
      // Rule: APP-10.
      // Arrange
      await JsonFileSettingsRepository(
        path,
      ).save(const AppSettings(soundsMuted: true));

      // Act
      final settings = await JsonFileSettingsRepository(path).load();

      // Assert
      expect([settings.musicMuted, settings.soundsMuted], [false, true]);
    });

    test('should_give_back_the_language_when_reopened', () async {
      // Rule: APP-11.
      // Arrange
      await JsonFileSettingsRepository(
        path,
      ).save(const AppSettings(language: AppLanguage.spanish));

      // Act
      final settings = await JsonFileSettingsRepository(path).load();

      // Assert
      expect(settings.language, AppLanguage.spanish);
    });

    test('should_follow_the_phone_when_the_file_names_no_language', () async {
      // Rule: APP-11.
      // Arrange: a file from before the language could be chosen.
      await File(path).writeAsString('{"musicMuted": true}');

      // Act
      final settings = await JsonFileSettingsRepository(path).load();

      // Assert
      expect(settings.language, AppLanguage.phone);
    });

    test(
      'should_mute_the_music_and_the_sounds_when_an_older_file_muted_the_sound',
      () async {
        // Rule: APP-10.
        // Arrange: a file from when one switch muted the music and the sounds.
        await File(path).writeAsString('{"muted": true}');

        // Act
        final settings = await JsonFileSettingsRepository(path).load();

        // Assert
        expect([settings.musicMuted, settings.soundsMuted], [true, true]);
      },
    );

    test('should_give_the_defaults_when_the_file_is_broken', () async {
      // Rule: APP-10.
      // Arrange
      await File(path).writeAsString('{"muted": tr');

      // Act
      final settings = await JsonFileSettingsRepository(path).load();

      // Assert
      expect(settings.musicMuted, isFalse);
    });

    test('should_give_back_the_featured_game_when_reopened', () async {
      // Rule: APP-01.
      // Arrange
      await JsonFileSettingsRepository(
        path,
      ).save(const AppSettings(featured: Optional.of(GameId('merge'))));

      // Act
      final settings = await JsonFileSettingsRepository(path).load();

      // Assert
      expect(_featuredIn(settings), const GameId('merge'));
    });

    test('should_feature_no_game_when_the_file_predates_the_choice', () async {
      // Rule: APP-01.
      // Arrange: a file written before the home screen featured a game.
      await File(path).writeAsString('{"muted": true}');

      // Act
      final settings = await JsonFileSettingsRepository(path).load();

      // Assert
      expect(
        [settings.musicMuted, _featuredIn(settings)],
        [true, const GameId('none')],
      );
    });

    test('should_read_effects_on_when_file_has_no_effects_field', () async {
      // Rule: APP-01.
      // Arrange: a file written before the visual effects could be turned off.
      await File(path).writeAsString('{"muted": true, "featured": "fit"}');

      // Act
      final settings = await JsonFileSettingsRepository(path).load();

      // Assert
      expect(settings.effects, isTrue);
    });

    test('should_keep_effects_off_when_written_and_read_back', () async {
      // Rule: APP-01.
      // Arrange
      await JsonFileSettingsRepository(
        path,
      ).save(const AppSettings(effects: false));

      // Act
      final settings = await JsonFileSettingsRepository(path).load();

      // Assert
      expect(settings.effects, isFalse);
    });

    test(
      'should_read_gesture_help_on_when_file_has_no_gesture_help_field',
      () async {
        // Rule: APP-01.
        // Arrange: a file written before the gesture help could be turned off.
        await File(
          path,
        ).writeAsString('{"muted": true, "featured": "fit", "effects": false}');

        // Act
        final settings = await JsonFileSettingsRepository(path).load();

        // Assert
        expect(settings.gestureHelp, isTrue);
      },
    );

    test('should_keep_gesture_help_off_when_written_and_read_back', () async {
      // Rule: APP-01.
      // Arrange
      await JsonFileSettingsRepository(
        path,
      ).save(const AppSettings(gestureHelp: false));

      // Act
      final settings = await JsonFileSettingsRepository(path).load();

      // Assert
      expect(settings.gestureHelp, isFalse);
    });
  });
}

/// The game [settings] feature, or an id no game has when none is picked.
GameId _featuredIn(AppSettings settings) => settings.featured.fold(
  some: (game) => game,
  none: () => const GameId('none'),
);
