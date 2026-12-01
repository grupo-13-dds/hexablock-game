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

    test(
      'should_not_throw_when_clearing_a_file_that_is_already_gone',
      () async {
        // Rule: API-01.
        // Arrange
        final store = JsonFilePlayerNameStore(path);

        // Act
        final cleared = store.clear();

        // Assert
        await expectLater(cleared, completes);
      },
    );

    test('should_clear_without_failing_when_cleared_twice_at_once', () async {
      // Rule: API-01.
      // Arrange
      final store = JsonFilePlayerNameStore(path);
      await store.keep('ana');

      // Act
      final cleared = Future.wait([store.clear(), store.clear()]);

      // Assert
      await expectLater(cleared, completes);
      expect(await _nameIn(store), isEmpty);
    });

    test('should_read_no_name_when_the_file_cannot_be_decoded', () async {
      // Rule: API-01.
      // Arrange
      File(path)
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync([0xff, 0xfe, 0xfd]);

      // Act
      final name = await _nameIn(JsonFilePlayerNameStore(path));

      // Assert
      expect(name, isEmpty);
    });
  });
}
