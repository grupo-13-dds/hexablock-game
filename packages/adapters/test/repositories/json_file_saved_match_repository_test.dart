import 'dart:convert';
import 'dart:io';

import 'package:adapters/repositories/json_file_saved_match_repository.dart';
import 'package:domain/engine/saved_match.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/slide_move.dart';
import 'package:test/test.dart';

import '../support/saved_match_support.dart';

/// What a test compares of a saved match: its JSON, as the repository writes it.
String _jsonOf(SavedMatch<SlideMove, MergeState> savedMatch) => jsonEncode({
  'states': [for (final state in savedMatch.states) mergeJson(state)],
  'moves': [for (final move in savedMatch.moves) mergeMapper.moveToJson(move)],
  'done': savedMatch.done,
  'phase': savedMatch.phase.name,
  'movesPlayed': savedMatch.movesPlayed,
  'elapsed': savedMatch.elapsed.inMicroseconds,
});

void main() {
  group('JsonFileSavedMatchRepository', () {
    late Directory folder;
    late String path;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('hexablock_match_');
      path = '${folder.path}${Platform.pathSeparator}merge_match.json';
    });

    tearDown(() async {
      await folder.delete(recursive: true);
    });

    JsonFileSavedMatchRepository<SlideMove, MergeState> store() =>
        JsonFileSavedMatchRepository(path, mergeMapper);

    SavedMatch<SlideMove, MergeState> savedMatchAfter(int moves) {
      final clock = FakeClock();
      final match = startedMerge(clock);
      for (var i = 0; i < moves; i++) {
        playFirstMergeMove(match, from: i);
      }
      match.undo();
      return mergeConverter(clock).capture(match);
    }

    Future<bool> keepsNothing() async =>
        (await store().load()).fold(some: (_) => false, none: () => true);

    test('should_keep_nothing_when_no_file_was_saved', () async {
      // Rule: MRG-13.
      // Arrange / Act
      final nothing = await keepsNothing();

      // Assert
      expect(nothing, isTrue);
    });

    test('should_keep_nothing_when_the_file_is_empty', () async {
      // Rule: MRG-13.
      // Arrange
      await File(path).writeAsString('  ');

      // Act
      final nothing = await keepsNothing();

      // Assert
      expect(nothing, isTrue);
    });

    test('should_keep_nothing_when_the_file_is_not_text', () async {
      // Rule: MRG-13.
      // Arrange
      await File(path).writeAsBytes([0xff, 0xfe, 0x00, 0xc3]);

      // Act
      final nothing = await keepsNothing();

      // Assert
      expect(nothing, isTrue);
    });

    test('should_keep_nothing_when_the_file_is_not_json', () async {
      // Rule: MRG-13.
      // Arrange
      await File(path).writeAsString('{"states": [oops');

      // Act
      final nothing = await keepsNothing();

      // Assert
      expect(nothing, isTrue);
    });

    test('should_keep_nothing_when_a_state_is_unreadable', () async {
      // Rule: MRG-13.
      // Arrange
      await store().save(savedMatchAfter(2));
      final saved = jsonDecode(await File(path).readAsString()) as Map;
      saved['states'] = [
        {'board': 'broken'},
      ];
      await File(path).writeAsString(jsonEncode(saved));

      // Act
      final nothing = await keepsNothing();

      // Assert
      expect(nothing, isTrue);
    });

    test('should_keep_nothing_when_the_file_has_another_version', () async {
      // Rule: MRG-13.
      // Arrange
      await store().save(savedMatchAfter(2));
      final saved = jsonDecode(await File(path).readAsString()) as Map;
      saved['version'] = mergeMapper.version + 1;
      await File(path).writeAsString(jsonEncode(saved));

      // Act
      final nothing = await keepsNothing();

      // Assert
      expect(nothing, isTrue);
    });

    test('should_keep_nothing_when_the_file_has_no_version', () async {
      // Rule: MRG-13.
      // Arrange
      await store().save(savedMatchAfter(2));
      final saved = jsonDecode(await File(path).readAsString()) as Map;
      saved.remove('version');
      await File(path).writeAsString(jsonEncode(saved));

      // Act
      final nothing = await keepsNothing();

      // Assert
      expect(nothing, isTrue);
    });

    test(
      'should_give_back_the_saved_match_when_a_new_store_reads_it',
      () async {
        // Rule: MRG-13.
        // Arrange
        final savedMatch = savedMatchAfter(3);
        await store().save(savedMatch);

        // Act
        final read = await store().load();

        // Assert
        expect(
          read.fold(some: _jsonOf, none: () => 'nothing'),
          _jsonOf(savedMatch),
        );
      },
    );

    test('should_keep_nothing_when_cleared', () async {
      // Rule: MRG-14.
      // Arrange
      final repository = store();
      await repository.save(savedMatchAfter(1));

      // Act
      await repository.clear();

      // Assert
      expect(await keepsNothing(), isTrue);
    });

    test('should_keep_the_last_match_whole_when_saves_overlap', () async {
      // Rule: MRG-13.
      // Arrange
      final repository = store();
      final savedMatches = [
        for (var moves = 1; moves <= 12; moves++) savedMatchAfter(moves),
      ];

      // Act: every save starts before the one before it has finished.
      await Future.wait([
        for (final savedMatch in savedMatches) repository.save(savedMatch),
      ]);

      // Assert
      final read = await store().load();
      expect(
        read.fold(some: _jsonOf, none: () => 'nothing'),
        _jsonOf(savedMatches.last),
      );
      expect(File('$path.tmp').existsSync(), isFalse);
    });

    test('should_read_after_the_pending_saves_when_loaded_at_once', () async {
      // Rule: MRG-13.
      // Arrange
      final repository = store();
      final savedMatch = savedMatchAfter(4);

      // Act
      final saving = repository.save(savedMatch);
      final read = await repository.load();
      await saving;

      // Assert
      expect(
        read.fold(some: _jsonOf, none: () => 'nothing'),
        _jsonOf(savedMatch),
      );
    });
  });
}
