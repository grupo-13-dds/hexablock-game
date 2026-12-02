import 'dart:io';

import 'package:adapters/repositories/json_file_settings_repository.dart';
import 'package:application/use_cases/app_settings.dart';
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
      expect(settings.muted, isFalse);
    });

    test('should_give_back_the_kept_settings_when_reopened', () async {
      // Rule: APP-10.
      // Arrange
      await JsonFileSettingsRepository(
        path,
      ).save(const AppSettings(muted: true));

      // Act
      final settings = await JsonFileSettingsRepository(path).load();

      // Assert
      expect(settings.muted, isTrue);
    });

    test('should_give_the_defaults_when_the_file_is_broken', () async {
      // Rule: APP-10.
      // Arrange
      await File(path).writeAsString('{"muted": tr');

      // Act
      final settings = await JsonFileSettingsRepository(path).load();

      // Assert
      expect(settings.muted, isFalse);
    });
  });
}
