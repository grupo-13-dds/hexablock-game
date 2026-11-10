import 'dart:io';

import 'package:domain/board/standard_board_builder.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/move_counter.dart';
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
) {
  final random = SeededRandom(1);
  return GameEngine<Color, PlacePiece, LinesState>(
    LinesRules(
      WeightedPieceSource([(_single, 1)]),
      const LinesScoring(),
      random,
    ),
    LinesState(
      board: StandardBoardBuilder<Color>(radius: 1).build(),
      tray: tray,
    ),
    initial: MenuState<Color, PlacePiece, LinesState>(),
    random: random,
    moveCounter: MoveCounter(),
    timer: MatchTimer(_FakeClock()),
  );
}

/// A radius-1 Merge match on [tiles], won on a 4, spawning only 2s.
GameEngine<MergeTile, SlideMove, MergeState<MergeTile>> _mergeEngine(
  Map<HexCoord, int> tiles,
) {
  final board = StandardBoardBuilder<MergeTile>(radius: 1).build();
  tiles.forEach((c, v) => board.place(c, MergeTile(v)));
  final random = SeededRandom(1);
  return GameEngine<MergeTile, SlideMove, MergeState<MergeTile>>(
    MergeRules.standard(
      WeightedPieceSource([(MergeTile(2), 1)]),
      MergeScoring<MergeTile>((t) => t.value),
      random,
      target: MergeTile(4),
    ),
    MergeState<MergeTile>(board: board),
    initial: MenuState<MergeTile, SlideMove, MergeState<MergeTile>>(),
    random: random,
    moveCounter: MoveCounter(),
    timer: MatchTimer(_FakeClock()),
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

    test(
      'should_print_the_final_score_and_stop_when_no_slide_changes_the_board',
      () {
        // Rule: MRG-09, MRG-10.
        // Arrange: a ring of 8s and 2s around an empty centre and a 16 west
        // of it. Sliding east moves the 16 to the centre and a 2 spawns
        // where it was: no two neighbours are equal and no tile is the
        // target 4, so the match is lost.
        final engine = _mergeEngine({
          const HexCoord(1, 0): 8,
          const HexCoord(1, -1): 2,
          const HexCoord(0, -1): 8,
          const HexCoord(-1, 0): 16,
          const HexCoord(-1, 1): 8,
          const HexCoord(0, 1): 2,
        });

        // Act: no "q" is given; the screen must stop on its own.
        final text = _run(
          (read, out) => playMerge(0, read, out, engine: engine),
          ['d'],
        );

        // Assert: a lost game is final (MRG-10).
        expect(
          text.trimRight(),
          endsWith('Game over: no slide changes the board. Final score: 0'),
        );
      },
    );
  });

  group('Fit screen', () {
    test('should_award_three_stars_when_level_one_is_solved_quickly', () {
      // Rule: FIT-06, FIT-12.
      // Arrange
      final inputs = _solveLevelOne;

      // Act
      final text = _run(
        (read, out) => playFit(read, out, clock: _FakeClock()),
        inputs,
      );

      // Assert
      expect(text, contains('placed tray piece 2 on row 1 pos 1 row 1 pos 2'));
      expect(text, contains('Solved! *** (3 of 3 stars) in 3 moves'));
    });

    test('should_keep_a_turned_piece_when_a_redo_is_refused', () {
      // Rule: FIT-06.
      // Arrange: nothing to redo yet, so piece B stays turned and fits.
      const inputs = ['1', '1 2 1', 'l 2', 'y', '2 1 1', 'q'];

      // Act
      final text = _run(
        (read, out) => playFit(read, out, clock: _FakeClock()),
        inputs,
      );

      // Assert
      expect(text, contains('placed tray piece 2 on row 1 pos 1 row 1 pos 2'));
    });

    test(
      'should_explain_a_rejection_in_rows_and_positions_when_a_move_fails',
      () {
        // Rule: FIT-05.
        // Arrange: piece B, not turned, would leave the figure below row 3.
        const inputs = ['1', '2 3 1', '4 1 1', 'q'];

        // Act
        final text = _run(
          (read, out) => playFit(read, out, clock: _FakeClock()),
          inputs,
        );

        // Assert
        expect(
          text,
          contains('REJECTED: the piece would stick out of the figure'),
        );
        expect(text, contains('Slot 4 is not in the tray (1..3).'));
      },
    );
  });

  group('Command line', () {
    test('should_exit_with_an_error_when_the_seed_is_not_a_number', () async {
      // Arrange
      const args = ['run', 'bin/play_cli.dart', '--seed', 'abc'];

      // Act
      final result = await Process.run(Platform.resolvedExecutable, args);

      // Assert
      expect(result.exitCode, 64);
      expect(result.stderr as String, contains('--seed needs a whole number'));
    });
  });
}
