import 'dart:io';

import 'package:domain/board/standard_board_builder.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/hex_shape_cell.dart';
import 'package:domain/geometry/hex_shape_composite.dart';
import 'package:domain/shared/piece.dart';
import 'package:domain/shared/seeded_random.dart';
import 'package:domain/shared/weighted_piece_source.dart';
import 'package:domain/variants/lines/color.dart';
import 'package:domain/variants/lines/lines_rules.dart';
import 'package:domain/variants/lines/lines_scoring.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';
import 'package:domain/variants/merge/merge_rules.dart';
import 'package:domain/variants/merge/merge_scoring.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/slide_move.dart';
import 'package:play_cli/fit_screen.dart';
import 'package:play_cli/lines_screen.dart';
import 'package:play_cli/merge_screen.dart';
import 'package:test/test.dart';

const _single = Piece<Color>(HexShapeCell(HexCoord(0, 0)), Color.red);
final _five = Piece<Color>(
  HexShapeComposite([for (var q = 0; q < 5; q++) HexShapeCell(HexCoord(q, 0))]),
  Color.blue,
);

/// A radius-1 Lines match whose tray is [tray]; a five-cell piece never fits.
GameEngine<Color, PlacePiece, LinesState> _linesEngine(
  List<Piece<Color>?> tray,
) => GameEngine<Color, PlacePiece, LinesState>(
  LinesRules(WeightedPieceSource([(_single, 1)]), const LinesScoring()),
  LinesState(
    board: StandardBoardBuilder<Color>(radius: 1).build(),
    tray: tray,
    random: SeededRandom(1),
  ),
  initial: MenuState<Color, PlacePiece, LinesState>(),
);

/// A radius-1 Merge match on [tiles], won on a 4, spawning only 2s.
GameEngine<MergeTile, SlideMove, MergeState<MergeTile>> _mergeEngine(
  Map<HexCoord, int> tiles,
) {
  final board = StandardBoardBuilder<MergeTile>(radius: 1).build();
  tiles.forEach((c, v) => board.place(c, MergeTile(v)));
  return GameEngine<MergeTile, SlideMove, MergeState<MergeTile>>(
    MergeRules.standard(
      WeightedPieceSource([(MergeTile(2), 1)]),
      MergeScoring<MergeTile>((t) => t.value),
      target: MergeTile(4),
    ),
    MergeState<MergeTile>(board: board, random: SeededRandom(1)),
    initial: MenuState<MergeTile, SlideMove, MergeState<MergeTile>>(),
  );
}

/// Stub of the clock: time moves only when a test sets [time].
final class _FakeClock implements IClock {
  Duration time = Duration.zero;

  @override
  Duration now() => time;
}

/// The moves that solve sample level 1: piece B comes turned, so it is
/// turned left once before it is placed.
const _solveLevelOne = ['1', '1 2 1', 'l 2', '2 1 1', '3 3 1'];

/// Plays [screen] with the scripted [inputs] and returns everything printed.
String _run(
  void Function(String? Function() read, StringSink out) screen,
  List<String> inputs,
) {
  final out = StringBuffer();
  final queue = List<String>.of(inputs);
  screen(() => queue.isEmpty ? null : queue.removeAt(0), out);
  return out.toString();
}

void main() {
  group('Lines screen', () {
    test(
      'should_explain_each_rejection_in_rows_and_positions_when_moves_fail',
      () {
        // Arrange: row 2 pos 2 is the centre (0, 0) of the radius-1 board.
        final engine = _linesEngine([_single, _single, _five]);

        // Act
        final text = _run(
          (read, out) => playLines(0, read, out, engine: engine),
          ['1 2 2', '2 2 2', '3 1 1', '0 1 1', '4 1 1', '2 9 9', 'q'],
        );

        // Assert
        expect(text, contains('placed tray piece 1 on row 2 pos 2'));
        expect(
          text,
          contains(
            'REJECTED: with @ on row 2 pos 2, the piece would cover row 2 pos 2, '
            'which is already filled',
          ),
        );
        expect(
          text,
          contains(
            'REJECTED: with @ on row 1 pos 1, the piece would stick out '
            'of the board',
          ),
        );
        expect(text, contains('Slot 0 is not in the tray (1..3).'));
        expect(text, contains('Slot 4 is not in the tray (1..3).'));
        expect(text, contains('Row 9 has no position 9 on this board.'));
      },
    );

    test('should_print_the_final_score_and_stop_when_no_piece_fits', () {
      // Arrange: after the single cell is placed only the five-cell piece is
      // left, and it can't fit on a radius-1 board.
      final engine = _linesEngine([_single, null, _five]);

      // Act: no "q" is given; the screen must stop on its own.
      final text = _run(
        (read, out) => playLines(0, read, out, engine: engine),
        ['1 2 2'],
      );

      // Assert
      expect(text, contains('Final score: 1'));
      expect(text.trimRight(), endsWith('Final score: 1'));
    });
  });

  group('Merge screen', () {
    test('should_announce_victory_and_stop_when_the_target_appears', () {
      // Arrange: two 2s on the centre row; sliding east makes the target 4.
      final engine = _mergeEngine({
        const HexCoord(-1, 0): 2,
        const HexCoord(0, 0): 2,
      });

      // Act: no "q" is given; the screen must stop on its own.
      final text = _run(
        (read, out) => playMerge(0, read, out, engine: engine),
        ['d'],
      );

      // Assert
      expect(text, contains('Slid east.'));
      expect(text, contains('You won! Final score: 4'));
    });

    test('should_not_announce_a_slide_when_the_engine_rejects_it', () {
      // Arrange: one tile already against the east edge.
      final engine = _mergeEngine({const HexCoord(1, 0): 2});

      // Act
      final text = _run(
        (read, out) => playMerge(0, read, out, engine: engine),
        ['d', 'q'],
      );

      // Assert
      expect(text, isNot(contains('Slid east.')));
      expect(text, contains('REJECTED: nothing moves'));
    });

    test('should_offer_undo_or_quit_when_no_slide_changes_the_board', () {
      // Arrange: a full board where no two neighbours are equal and no tile
      // is the target 4.
      final engine = _mergeEngine({
        HexCoord.origin: 16,
        const HexCoord(1, 0): 2,
        const HexCoord(1, -1): 8,
        const HexCoord(0, -1): 2,
        const HexCoord(-1, 0): 8,
        const HexCoord(-1, 1): 2,
        const HexCoord(0, 1): 8,
      });

      // Act
      final text = _run(
        (read, out) => playMerge(0, read, out, engine: engine),
        ['d', 'a', 'q'],
      );

      // Assert
      expect(text, contains('Game over: no slide changes the board.'));
      expect(text, contains('Use u or q.'));
    });
  });

  group('Fit screen', () {
    test('should_award_three_stars_when_level_one_is_solved_quickly', () {
      // Rule: FIT-06, FIT-12.
      // Act
      final text = _run(
        (read, out) => playFit(read, out, clock: _FakeClock()),
        _solveLevelOne,
      );

      // Assert
      expect(text, contains('placed tray piece 2 on row 1 pos 1 row 1 pos 2'));
      expect(text, contains('Solved! *** (3 of 3 stars) in 3 moves'));
    });

    test('should_keep_a_turned_piece_when_a_redo_is_refused', () {
      // Rule: FIT-06.
      // Act: nothing to redo yet, so piece B stays turned and fits.
      final text = _run(
        (read, out) => playFit(read, out, clock: _FakeClock()),
        ['1', '1 2 1', 'l 2', 'y', '2 1 1', 'q'],
      );

      // Assert
      expect(text, contains('placed tray piece 2 on row 1 pos 1 row 1 pos 2'));
    });

    test('should_keep_the_move_count_when_a_move_is_undone_and_redone', () {
      // Rule: FIT-10.
      // Act
      final text = _run(
        (read, out) => playFit(read, out, clock: _FakeClock()),
        ['1', '1 2 1', 'u', 'y', 'q'],
      );

      // Assert
      expect(text, contains('move undone'));
      expect(text, contains('move redone'));
      expect('Moves: 1 '.allMatches(text).length, 3);
    });

    test('should_take_stars_for_time_when_the_level_is_slow', () {
      // Rule: FIT-13.
      // Arrange
      final clock = _FakeClock();
      final inputs = List<String>.of(_solveLevelOne);

      // Act: 61 s pass before the last placement (second limit: 60 s).
      final text = _run((read, out) {
        playFit(
          () {
            if (inputs.length == 1) clock.time = const Duration(seconds: 61);
            return inputs.isEmpty ? null : inputs.removeAt(0);
          },
          out,
          clock: clock,
        );
      }, const []);

      // Assert
      expect(text, contains('Solved! * (1 of 3 stars) in 3 moves'));
    });

    test('should_explain_a_rejection_in_rows_and_positions', () {
      // Rule: FIT-05.
      // Act: piece B, not turned, would leave the figure below row 3.
      final text = _run(
        (read, out) => playFit(read, out, clock: _FakeClock()),
        ['1', '2 3 1', '4 1 1', 'q'],
      );

      // Assert
      expect(
        text,
        contains('REJECTED: the piece would stick out of the figure'),
      );
      expect(text, contains('Slot 4 is not in the tray (1..3).'));
    });
  });

  group('Command line', () {
    test('should_exit_with_an_error_when_the_seed_is_not_a_number', () async {
      // Act
      final result = await Process.run(Platform.resolvedExecutable, [
        'run',
        'bin/play_cli.dart',
        '--seed',
        'abc',
      ]);

      // Assert
      expect(result.exitCode, 64);
      expect(result.stderr as String, contains('--seed needs a whole number'));
    });
  });
}
