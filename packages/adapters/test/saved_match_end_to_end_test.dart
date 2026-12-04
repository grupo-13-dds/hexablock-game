import 'package:domain/variants/merge/events/i_merge_event.dart';
import 'dart:io';

import 'package:adapters/repositories/json_file_saved_match_repository.dart';
import 'package:domain/engine/commands/move_command.dart';
import 'package:domain/variants/lines/events/i_lines_event.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/saved_match.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/move_counter.dart';
import 'package:domain/engine/seeded_random.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/variants/lines/piece_color.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/slide_move.dart';
import 'package:test/test.dart';

import 'support/saved_match_support.dart';

/// [savedMatch] written to a file at [path] and read back by a new store, as
/// after the app was closed.
Future<SavedMatch<TMove, TState>> _throughAFile<TMove, TState>(
  String path,
  SavedMatch<TMove, TState> savedMatch,
  JsonFileSavedMatchRepository<TMove, TState> Function(String path) store,
) async {
  await store(path).save(savedMatch);
  final read = await store(path).load();
  return read.fold(
    some: (kept) => kept,
    none: () => throw StateError('nothing was read back'),
  );
}

void main() {
  late Directory folder;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('hexablock_end_to_end_');
  });

  tearDown(() async {
    await folder.delete(recursive: true);
  });

  String fileFor(String game) =>
      '${folder.path}${Platform.pathSeparator}${game}_match.json';

  group('A saved Merge match', () {
    test(
      'should_continue_like_the_original_when_reopened_from_its_file',
      () async {
        // Rule: MRG-13.
        // Arrange
        final clock = FakeClock();
        final original = startedMerge(clock);
        for (var i = 0; i < 8; i++) {
          playFirstMergeMove(original, from: i);
        }
        original.undo();
        final kept = await _throughAFile(
          fileFor('merge'),
          mergeConverter(clock).capture(original),
          (path) => JsonFileSavedMatchRepository(path, mergeMapper),
        );
        final reopened = mergeConverter(clock).restore(kept)..resume();

        // Act
        final redone = [original.redo().accepted, reopened.redo().accepted];
        for (var i = 0; i < 10; i++) {
          playFirstMergeMove(original, from: i * 5);
          playFirstMergeMove(reopened, from: i * 5);
        }

        // Assert
        expect(redone, [true, true]);
        expect(
          mergeJson(reopened.copyState()),
          mergeJson(original.copyState()),
        );
        expect(reopened.moves, original.moves);
      },
    );

    test('should_reopen_on_game_over_when_it_was_lost', () async {
      // Rule: MRG-14.
      // Arrange
      final clock = FakeClock();
      final original = startedMerge(clock, seed: 3);
      var turn = 0;
      while (original.phase == MatchPhase.playing && turn < 2000) {
        if (!playFirstMergeMove(original)) break;
        turn++;
      }

      // Act
      final kept = await _throughAFile(
        fileFor('merge'),
        mergeConverter(clock).capture(original),
        (path) => JsonFileSavedMatchRepository(path, mergeMapper),
      );
      final reopened = mergeConverter(clock).restore(kept);

      // Assert
      expect(original.phase, MatchPhase.gameOver);
      expect(reopened.phase, MatchPhase.gameOver);
    });
  });

  group('A saved Lines match', () {
    test(
      'should_continue_like_the_original_when_reopened_from_its_file',
      () async {
        // Rule: LIN-13.
        // Arrange
        final clock = FakeClock()..time = const Duration(seconds: 2);
        final original = startedLines(clock);
        for (var i = 0; i < 5; i++) {
          playFirstLinesMove(original);
        }
        clock.time = const Duration(seconds: 50);
        final kept = await _throughAFile(
          fileFor('lines'),
          linesConverter(clock).capture(original),
          (path) => JsonFileSavedMatchRepository(path, linesMapper),
        );
        final reopened = linesConverter(clock).restore(kept);

        // Act
        original.pause();
        reopened.resume();
        original.resume();
        for (var i = 0; i < 5; i++) {
          playFirstLinesMove(original);
          playFirstLinesMove(reopened);
        }

        // Assert
        expect(
          linesJson(reopened.copyState()),
          linesJson(original.copyState()),
        );
        expect(
          [reopened.moves, reopened.elapsed],
          [original.moves, original.elapsed],
        );
      },
    );
  });

  group('The saved timeline', () {
    test(
      'should_link_each_merge_move_to_the_next_when_played_back_and_forth',
      () {
        // Rule: MRG-13. A command's after copy must be the next command's
        // before copy; SavedMatchConverter keeps one state per move because of it.
        // Arrange
        final clock = FakeClock();
        final match = startedMerge(clock, seed: 21);
        final random = SeededRandom(9);
        final opener =
            GameEngine<MergeTile, SlideMove, MergeState, IMergeEvent>(
              mergeFactory.createRules(
                mergeFactory.createScoringPolicy(
                  MoveCounter(),
                  MatchTimer(clock),
                ),
                MoveCounter(),
                MatchTimer(clock),
              ),
              match.copyState(),
            );
        final afters = <String>[];
        final befores = <String>[];

        // Act: after each step, the history's last done command and the
        // next one must meet.
        for (
          var turn = 0;
          turn < 200 && match.phase == MatchPhase.playing;
          turn++
        ) {
          switch (random.nextInt(5)) {
            case 0:
              match.undo();
            case 1:
              match.redo();
            default:
              final before = match.history.done;
              if (!playFirstMergeMove(match, from: random.nextInt(6))) break;
              if (before.isNotEmpty) {
                afters.add(
                  mergeJson((opener..restore(before.last.after)).copyState()),
                );
                befores.add(
                  mergeJson(
                    (opener..restore(match.history.done.last.before))
                        .copyState(),
                  ),
                );
              }
          }
        }

        // Assert
        expect(afters.length, greaterThan(20));
        expect(befores, afters);
      },
    );

    test('should_link_each_lines_move_to_the_next_when_played_in_a_row', () {
      // Rule: LIN-13. Lines keeps no history, but its moves are commands
      // too; each one's after copy must be the next one's before copy.
      // Arrange
      final clock = FakeClock();
      final engine =
          GameEngine<PieceColor, PlacePiece, LinesState, ILinesEvent>(
            linesFactory.createRules(
              linesFactory.createScoringPolicy(
                MoveCounter(),
                MatchTimer(clock),
              ),
              MoveCounter(),
              MatchTimer(clock),
            ),
            startedLines(clock, seed: 5).copyState(),
          );
      final opener =
          GameEngine<PieceColor, PlacePiece, LinesState, ILinesEvent>(
            linesFactory.createRules(
              linesFactory.createScoringPolicy(
                MoveCounter(),
                MatchTimer(clock),
              ),
              MoveCounter(),
              MatchTimer(clock),
            ),
            engine.copyState(),
          );
      final played =
          <MoveCommand<PieceColor, PlacePiece, LinesState, ILinesEvent>>[];

      // Act
      for (var turn = 0; turn < 30; turn++) {
        final cells = engine.state.board.outline.cells.toList();
        for (var tries = 0; tries < 3 * cells.length; tries++) {
          final command =
              MoveCommand<PieceColor, PlacePiece, LinesState, ILinesEvent>(
                engine,
                PlacePiece(tries % 3, cells[tries ~/ 3]),
              );
          if (command.execute().accepted) {
            played.add(command);
            break;
          }
        }
      }

      // Assert
      expect(played.length, greaterThan(10));
      for (var i = 0; i + 1 < played.length; i++) {
        expect(
          linesJson((opener..restore(played[i + 1].before)).copyState()),
          linesJson((opener..restore(played[i].after)).copyState()),
        );
      }
    });
  });
}
