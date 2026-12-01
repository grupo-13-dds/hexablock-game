import 'dart:io';

import 'package:adapters/repositories/json_file_token_store.dart';
import 'package:application/ports/access_token.dart';
import 'package:domain/shared/optional.dart';
import 'package:test/test.dart';

/// The value of the token [read] gives back, or `none` when it gives nothing.
String _valueOf(Optional<AccessToken> read) =>
    read.fold(some: (token) => token.value, none: () => 'none');

void main() {
  group('JsonFileTokenStore', () {
    late Directory folder;
    late String path;

    setUp(() {
      folder = Directory.systemTemp.createTempSync('hexablock_token_');
      path =
          '${folder.path}${Platform.pathSeparator}auth${Platform.pathSeparator}token.json';
    });

    tearDown(() => folder.deleteSync(recursive: true));

    test('should_read_no_token_when_nobody_signed_in', () async {
      // Rule: API-01.
      // Act
      final token = await JsonFileTokenStore(path).read();

      // Assert
      expect(_valueOf(token), 'none');
    });

    test(
      'should_read_the_kept_token_when_a_new_store_opens_the_file',
      () async {
        // Rule: API-01.
        // Arrange
        final token = AccessToken('jwt', DateTime.utc(2026, 12, 3, 13));
        await JsonFileTokenStore(path).keep(token);

        // Act
        final read = await JsonFileTokenStore(path).read();

        // Assert
        expect(_valueOf(read), 'jwt');
      },
    );

    test('should_read_no_token_when_it_was_cleared', () async {
      // Rule: API-01.
      // Arrange
      final store = JsonFileTokenStore(path);
      await store.keep(AccessToken('jwt', DateTime.utc(2026, 12)));

      // Act
      await store.clear();

      // Assert
      expect(_valueOf(await store.read()), 'none');
    });

    test('should_read_no_token_when_the_file_is_broken', () async {
      // Rule: API-01.
      // Arrange
      File(path)
        ..createSync(recursive: true)
        ..writeAsStringSync('not json');

      // Rule: API-01.
      // Act
      final token = await JsonFileTokenStore(path).read();

      // Assert
      expect(_valueOf(token), 'none');
    });
  });
}
