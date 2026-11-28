import 'dart:io';

import 'package:adapters/repositories/json_file_player_name_store.dart';
import 'package:test/test.dart';

/// The username [store] reads, or an empty text when none is kept.
Future<String> _nameIn(JsonFilePlayerNameStore store) async =>
    (await store.read()).fold(some: (name) => name, none: () => '');

void main() {
  group('JsonFilePlayerNameStore', () {
    late Directory folder;
    late String path;

    setUp(() {
      folder = Directory.systemTemp.createTempSync('hexablock_name_');
      path =
          '${folder.path}${Platform.pathSeparator}auth${Platform.pathSeparator}player.json';
    });

    tearDown(() => folder.deleteSync(recursive: true));

    test('should_read_no_name_when_nobody_signed_in', () async {
      // Rule: API-01.
      // Arrange
      final store = JsonFilePlayerNameStore(path);

      // Act
      final name = await _nameIn(store);

      // Assert
      expect(name, isEmpty);
    });

    test('should_read_the_kept_name_when_a_new_store_opens_the_file', () async {
      // Rule: API-01.
      // Arrange
      await JsonFilePlayerNameStore(path).keep('ana');

      // Act
      final name = await _nameIn(JsonFilePlayerNameStore(path));

      // Assert
      expect(name, 'ana');
    });

    test('should_read_no_name_when_it_was_cleared', () async {
      // Rule: API-01.
      // Arrange
      final store = JsonFilePlayerNameStore(path);
      await store.keep('ana');

      // Act
      await store.clear();

      // Assert
      expect(await _nameIn(store), isEmpty);
    });

    test('should_read_no_name_when_the_file_is_not_json', () async {
      // Arrange
      File(path)
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('not json');

      // Act
      final name = await _nameIn(JsonFilePlayerNameStore(path));

      // Assert
      expect(name, isEmpty);
    });
  });
}
