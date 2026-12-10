import 'dart:io';

import 'package:adapters/repositories/json_file_level_copy_repository.dart';
import 'package:application/ports/level_file.dart';
import 'package:test/test.dart';

void main() {
  group('JsonFileLevelCopyRepository', () {
    const bundled = '[{"levelId":"a","revision":1}]';
    late Directory folder;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('hexablock_levels_');
    });

    tearDown(() async {
      await folder.delete(recursive: true);
    });

    test(
      'should_give_the_kept_copy_when_a_new_repository_reads_its_file',
      () async {
        // Rule: FIT-18.
        // Arrange
        final path = '${folder.path}/levels/fit.json';
        await JsonFileLevelCopyRepository(
          path,
          bundled,
        ).keep(const LevelFile(20, '[{"levelId":"b"}]'));

        // Act
        final current = await JsonFileLevelCopyRepository(
          path,
          bundled,
        ).current();

        // Assert
        expect(current.revision, 20);
        expect(current.records, '[{"levelId":"b"}]');
      },
    );

    test('should_give_the_bundled_levels_when_no_copy_was_kept', () async {
      // Rule: FIT-18.
      // Arrange
      final repository = JsonFileLevelCopyRepository(
        '${folder.path}/levels/fit.json',
        bundled,
      );

      // Act
      final current = await repository.current();

      // Assert
      expect(current.revision, 1);
      expect(current.records, bundled);
    });

    test('should_give_the_bundled_levels_when_the_copy_is_not_text', () async {
      // Rule: FIT-18.
      // Arrange
      final path = '${folder.path}/fit.json';
      await File(path).writeAsBytes([0xff, 0xfe, 0xfd]);
      final repository = JsonFileLevelCopyRepository(path, bundled);

      // Act
      final current = await repository.current();

      // Assert
      expect(current.records, bundled);
    });
  });
}
