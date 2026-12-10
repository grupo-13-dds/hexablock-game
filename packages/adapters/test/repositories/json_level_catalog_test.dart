import 'dart:convert';
import 'dart:io';

import 'package:adapters/mappers/fit_level_json_mapper.dart';
import 'package:adapters/mappers/i_level_json_mapper.dart';
import 'package:adapters/repositories/json_level_catalog.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/shared/piece.dart';
import 'package:domain/variants/fit/fit_level.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:test/test.dart';

/// Reads a level's content as its single `name` field, so the catalog's
/// tests depend on no game; a content without a name breaks the "rules".
final class _FakeNamedLevelMapper implements ILevelJsonMapper<String> {
  @override
  String fromJson(LevelId id, Map<String, Object?> content) =>
      switch (content['name']) {
        final String name => '${id.value}:$name',
        _ => throw FormatException('a level needs a name', content),
      };
}

Map<String, Object?> _record(
  String id,
  int order, {
  bool published = true,
  String name = 'level',
  bool named = true,
}) => {
  'gameId': 'test',
  'levelId': id,
  'order': order,
  'title': 'Level $id',
  'difficulty': 1,
  'published': published,
  'revision': 1,
  'updatedAt': '2026-11-24T00:00:00Z',
  'content': named ? {'name': name} : <String, Object?>{},
};

JsonLevelCatalog<String> _catalog(List<Map<String, Object?>> records) =>
    JsonLevelCatalog<String>(jsonEncode(records), _FakeNamedLevelMapper());

void main() {
  group('JsonLevelCatalog', () {
    test(
      'should_list_the_levels_by_order_when_the_file_is_out_of_order',
      () async {
        // Arrange
        final catalog = _catalog([_record('b', 2), _record('a', 1)]);

        // Act
        final ids = await catalog.levelIds();

        // Assert
        expect(ids, [LevelId('a'), LevelId('b')]);
      },
    );

    test('should_hide_a_level_when_it_is_unpublished', () async {
      // Arrange
      final catalog = _catalog([
        _record('a', 1),
        _record('b', 2, published: false),
      ]);

      // Act
      final ids = await catalog.levelIds();

      // Assert
      expect(ids, [LevelId('a')]);
    });

    test('should_leave_out_a_level_when_its_content_is_refused', () async {
      // Arrange
      final catalog = _catalog([
        _record('a', 1),
        _record('b', 2, named: false),
      ]);

      // Act
      final ids = await catalog.levelIds();

      // Assert
      expect(ids, [LevelId('a')]);
    });

    test('should_leave_out_a_record_when_it_is_malformed', () async {
      // Rule: FIT-17.
      // Arrange
      final catalog = _catalog([
        _record('a', 1),
        {'levelId': 'b', 'published': true},
      ]);

      // Act
      final ids = await catalog.levelIds();

      // Assert
      expect(ids, [LevelId('a')]);
    });

    test('should_keep_one_level_when_two_ids_differ_only_in_spaces', () async {
      // Rule: FIT-17.
      // Arrange
      final catalog = _catalog([
        _record('a', 1, name: 'first'),
        _record('a ', 2, name: 'second'),
      ]);

      // Act
      final ids = await catalog.levelIds();

      // Assert
      expect(ids, [LevelId('a')]);
    });

    test(
      'should_keep_a_later_record_when_the_first_with_its_id_is_refused',
      () async {
        // Rule: FIT-17.
        // Arrange
        final catalog = _catalog([
          _record('a', 1, named: false),
          _record('a', 2, name: 'second'),
        ]);

        // Act
        final level = await catalog.level(LevelId('a'));

        // Assert
        expect(level, 'a:second');
      },
    );

    test(
      'should_keep_a_later_record_when_the_first_with_its_id_is_malformed',
      () async {
        // Rule: FIT-17.
        // Arrange
        final catalog = _catalog([
          {'levelId': 'a', 'published': true},
          _record('a', 2, name: 'second'),
        ]);

        // Act
        final level = await catalog.level(LevelId('a'));

        // Assert
        expect(level, 'a:second');
      },
    );

    test(
      'should_keep_the_first_level_when_two_records_share_a_level_id',
      () async {
        // Rule: FIT-17.
        // Arrange
        final catalog = _catalog([
          _record('a', 1, name: 'first'),
          _record('a', 2, name: 'second'),
        ]);

        // Act
        final level = await catalog.level(LevelId('a'));

        // Assert
        expect(level, 'a:first');
      },
    );

    test('should_give_the_mapped_level_when_asked_by_its_id', () async {
      // Arrange
      final catalog = _catalog([_record('a', 1, name: 'first')]);

      // Act
      final level = await catalog.level(LevelId('a'));

      // Assert
      expect(level, 'a:first');
    });

    test('should_throw_argument_error_when_the_id_is_not_listed', () async {
      // Arrange
      final catalog = _catalog([_record('a', 1)]);

      // Act
      Future<String> level() => catalog.level(LevelId('missing'));

      // Assert
      expect(level, throwsArgumentError);
    });

    test('should_throw_format_exception_when_the_file_is_not_a_list', () {
      // Arrange
      const json = '{"levelId": "a"}';

      // Act
      JsonLevelCatalog<String> read() =>
          JsonLevelCatalog<String>(json, _FakeNamedLevelMapper());

      // Assert
      expect(read, throwsFormatException);
    });

    test(
      'should_read_fifteen_levels_when_given_the_bundled_fit_file',
      () async {
        // Rule: APP-05.
        // Arrange
        final json = File(
          '../../app/assets/levels/fit.json',
        ).readAsStringSync();

        // Act
        final ids = await JsonLevelCatalog(
          json,
          const FitLevelJsonMapper(HexGeometry()),
        ).levelIds();

        // Assert
        expect(ids, hasLength(15));
      },
    );

    test(
      'should_load_every_published_level_when_given_the_bundled_fit_file',
      () async {
        // Rule: FIT-17.
        // Arrange: the catalog leaves a broken level out silently, so this
        // test is what tells a level designer that a shipped level broke.
        final json = File(
          '../../app/assets/levels/fit.json',
        ).readAsStringSync();
        final published = [
          for (final record in jsonDecode(json) as List<Object?>)
            if (record case {'published': true, 'levelId': final String id})
              id.trim(),
        ];

        // Act
        final ids = await JsonLevelCatalog(
          json,
          const FitLevelJsonMapper(HexGeometry()),
        ).levelIds();

        // Assert
        expect([for (final id in ids) id.value], unorderedEquals(published));
      },
    );

    test(
      'should_solve_every_bundled_level_when_its_pieces_are_turned_and_placed',
      () async {
        // Rule: FIT-02, FIT-06.
        // Arrange
        final json = File(
          '../../app/assets/levels/fit.json',
        ).readAsStringSync();
        final catalog = JsonLevelCatalog(
          json,
          const FitLevelJsonMapper(HexGeometry()),
        );
        final levels = [
          for (final id in await catalog.levelIds()) await catalog.level(id),
        ];

        // Act
        final unsolved = [
          for (final level in levels)
            if (!_solvable(level)) level.id.value,
        ];

        // Assert
        expect(unsolved, isEmpty);
      },
    );
  });

  group('JsonLevelCatalog.strict', () {
    test('should_refuse_the_file_when_a_published_level_is_refused', () async {
      // Rule: FIT-18.
      // Arrange
      final json = jsonEncode([_record('a', 1), _record('b', 2, named: false)]);

      // Act
      JsonLevelCatalog<String> read() =>
          JsonLevelCatalog.strict(json, _FakeNamedLevelMapper());

      // Assert
      expect(read, throwsFormatException);
    });

    test('should_hide_a_level_when_it_is_unpublished', () async {
      // Rule: FIT-18.
      // Arrange
      final json = jsonEncode([
        _record('a', 1),
        _record('b', 2, published: false),
      ]);

      // Act
      final catalog = JsonLevelCatalog.strict(json, _FakeNamedLevelMapper());

      // Assert
      expect(await catalog.levelIds(), [LevelId('a')]);
    });

    test('should_refuse_the_file_when_no_level_is_published', () async {
      // Rule: FIT-18.
      // Arrange
      final json = jsonEncode([_record('a', 1, published: false)]);

      // Act
      JsonLevelCatalog<String> read() =>
          JsonLevelCatalog.strict(json, _FakeNamedLevelMapper());

      // Assert
      expect(read, throwsFormatException);
    });
  });
}

/// Whether [level]'s pieces, each turned by some multiple of 60 degrees
/// (FIT-06), fill its figure exactly: a search that always fills the
/// smallest empty cell first.
bool _solvable(FitLevel level) =>
    _fill(level.figure.toSet(), <ICoord>{}, level.pieces.toList());

bool _fill(Set<ICoord> figure, Set<ICoord> filled, List<Piece<PieceId>> left) {
  if (left.isEmpty) return filled.length == figure.length;
  final target = (figure.difference(filled).toList()..sort()).first;
  for (var index = 0; index < left.length; index++) {
    for (var turn = 0; turn < 6; turn++) {
      final turned = left[index].rotated(turn).footprint.cells;
      for (final cell in turned) {
        final placed = left[index].rotated(turn).cellsAt(target - cell).toSet();
        if (!placed.every((c) => figure.contains(c) && !filled.contains(c))) {
          continue;
        }
        final rest = [...left]..removeAt(index);
        if (_fill(figure, filled.union(placed), rest)) return true;
      }
    }
  }
  return false;
}
