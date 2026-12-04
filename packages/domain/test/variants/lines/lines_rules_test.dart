import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/geometry/hex_axis.dart';
import 'package:domain/engine/lost.dart';
import 'package:domain/engine/still_playing.dart';
import 'package:domain/geometry/shape_cell.dart';
import 'package:domain/geometry/shape_composite.dart';
import 'package:domain/board/board.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/shared/piece.dart';
import 'package:domain/shared/piece_tray.dart';
import 'package:domain/engine/seeded_random.dart';
import 'package:domain/variants/lines/lines_piece_source.dart';
import 'package:domain/variants/lines/piece_color.dart';
import 'package:domain/variants/lines/events/i_lines_event.dart';
import 'package:domain/variants/lines/events/i_lines_event_visitor.dart';
import 'package:domain/variants/lines/events/lines_cleared.dart';
import 'package:domain/variants/lines/events/lines_piece_placed.dart';
import 'package:domain/variants/lines/lines_factory.dart';
import 'package:domain/variants/lines/lines_rules.dart';
import 'package:domain/variants/lines/lines_scoring.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';
import 'package:domain/variants/lines/events/tray_refilled.dart';
import 'package:test/test.dart';

import '../../engine/fake_game.dart';
import '../../geometry/fake_square_grid.dart';
import '../../support/fake_repeating_piece_source.dart';
import 'lines_helpers.dart';

/// The rules the factory assembles, with its scoring policy and decorators.
IGameRules<PieceColor, PlacePiece, LinesState, ILinesEvent> _factoryRules() {
  const factory = LinesFactory(HexGeometry());
  final moves = FakeMoveCounter();
  final time = FakeTimed();
  return factory.createRules(
    factory.createScoringPolicy(moves, time),
    moves,
    time,
  );
}

void main() {
  final rules = LinesRules(const LinesScoring(), HexAxis.values);
  // Radius 1: ring cells (1,-1), (-1,0), (0,1) and the center are filled, so
  // only the isolated cells (1,0), (0,-1), (-1,1) stay empty.
  const crowded = [
    HexCoord(0, 0),
    HexCoord(1, -1),
    HexCoord(-1, 0),
    HexCoord(0, 1),
  ];

  group('LinesRules', () {
    test(
      'should_deal_the_new_tray_after_clearing_when_the_last_slot_completes_a_line',
      () {
        // Rule: LIN-02, LIN-05.
        // Arrange: slots 0 and 1 are played, and four cells of the row r = 0
        // are filled, so the last piece completes the row.
        final state = stateWith(
          filled: const [
            HexCoord(-2, 0),
            HexCoord(-1, 0),
            HexCoord(0, 0),
            HexCoord(1, 0),
          ],
          usedSlots: {0, 1},
        );

        // Act
        final result = rules.takeTurn(
          state,
          const PlacePiece(2, HexCoord(2, 0)),
        );

        // Assert: the line clears before the new tray is dealt.
        expect(result.events.map((event) => event.runtimeType).toList(), [
          LinesPiecePlaced,
          LinesCleared,
          TrayRefilled,
        ]);
        expect(result.state.tray.usedSlots, isEmpty);
      },
    );

    test('should_clear_the_line_when_it_is_completed_on_the_q_axis', () {
      // Rule: LIN-05.
      // Arrange
      final state = stateWith(
        filled: [const HexCoord(0, -2), const HexCoord(1, -2)],
      );

      // Act
      final result = rules.takeTurn(
        state,
        const PlacePiece(0, HexCoord(2, -2)),
      );

      // Assert
      expect(result.accepted, isTrue);
      expect(result.state.board.cellCount, 0);
      expect(result.events.whereType<LinesCleared>().single.lineCount, 1);
      expect(result.state.streak, 1);
    });

    test('should_clear_the_line_when_it_is_completed_on_the_r_axis', () {
      // Rule: LIN-05.
      // Arrange
      final state = stateWith(
        filled: [const HexCoord(-2, 0), const HexCoord(-2, 1)],
      );

      // Act
      final result = rules.takeTurn(
        state,
        const PlacePiece(0, HexCoord(-2, 2)),
      );

      // Assert
      expect(result.state.board.cellCount, 0);
      expect(result.events.whereType<LinesCleared>().single.lineCount, 1);
    });

    test('should_clear_the_line_when_it_is_completed_on_the_s_axis', () {
      // Rule: LIN-05.
      // Arrange
      final state = stateWith(
        filled: [const HexCoord(2, 0), const HexCoord(1, 1)],
      );

      // Act
      final result = rules.takeTurn(state, const PlacePiece(0, HexCoord(0, 2)));

      // Assert
      expect(result.state.board.cellCount, 0);
      expect(result.events.whereType<LinesCleared>().single.lineCount, 1);
    });

    test(
      'should_report_two_lines_and_a_combo_when_one_cell_completes_both',
      () {
        // Rule: LIN-05, LIN-06, LIN-07.
        // Arrange: the cell (2,-2) closes row r=-2 and column q=2 at once.
        final state = stateWith(
          filled: [
            const HexCoord(0, -2),
            const HexCoord(1, -2),
            const HexCoord(2, -1),
            const HexCoord(2, 0),
          ],
        );

        // Act
        final result = rules.takeTurn(
          state,
          const PlacePiece(0, HexCoord(2, -2)),
        );

        // Assert: 1 cell + 2 lines x 10 x 2 (combo) = 41.
        expect(result.events.whereType<LinesCleared>().single.lineCount, 2);
        expect(result.points, 41);
      },
    );

    test('should_clear_a_shared_cell_once_when_two_lines_cross_on_it', () {
      // Rule: LIN-05.
      // Arrange
      final state = stateWith(
        filled: [
          const HexCoord(0, -2),
          const HexCoord(1, -2),
          const HexCoord(2, -1),
          const HexCoord(2, 0),
        ],
      );

      // Act
      final result = rules.takeTurn(
        state,
        const PlacePiece(0, HexCoord(2, -2)),
      );

      // Assert: 3 + 3 cells minus the shared one.
      final cleared = result.events.whereType<LinesCleared>().single.cells;
      expect(cleared, hasLength(5));
      expect(cleared.toSet(), hasLength(5));
    });

    test('should_not_clear_anything_when_no_line_is_complete', () {
      // Rule: LIN-05.
      // Arrange
      final state = stateWith();

      // Act
      final result = rules.takeTurn(state, const PlacePiece(0, HexCoord(0, 0)));

      // Assert
      expect(result.state.board.cellCount, 1);
      expect(result.events.whereType<LinesCleared>(), isEmpty);
      expect(result.state.streak, 0);
    });

    test('should_reject_the_move_when_a_cell_is_outside_the_board', () {
      // Rule: LIN-04.
      // Arrange
      final state = stateWith();

      // Act
      final result = rules.takeTurn(state, const PlacePiece(0, HexCoord(3, 0)));

      // Assert
      expect(result.accepted, isFalse);
      expect(result.reason, contains('outside the board'));
      expect(result.events, isEmpty);
      expect(result.state.board.cellCount, 0);
    });

    test('should_reject_the_move_when_the_cell_is_already_filled', () {
      // Rule: LIN-04.
      // Arrange
      final state = stateWith(filled: [const HexCoord(0, 0)]);

      // Act
      final result = rules.takeTurn(state, const PlacePiece(0, HexCoord(0, 0)));

      // Assert
      expect(result.accepted, isFalse);
      expect(result.reason, contains('already filled'));
    });

    test('should_reject_the_move_when_the_slot_was_used', () {
      // Rule: LIN-04.
      // Arrange
      final state = stateWith(usedSlots: {0});

      // Act
      final validation = rules.validate(
        state,
        const PlacePiece(0, HexCoord(0, 0)),
      );

      // Assert
      expect(validation.accepted, isFalse);
      expect(validation.reason, contains('already used'));
    });

    test('should_reject_the_move_when_the_slot_is_not_in_the_tray', () {
      // Rule: LIN-04.
      // Arrange
      final state = stateWith();

      // Act
      final validation = rules.validate(
        state,
        const PlacePiece(3, HexCoord(0, 0)),
      );

      // Assert
      expect(validation.accepted, isFalse);
    });

    test('should_not_change_the_given_state_when_a_move_is_applied', () {
      // Arrange
      final state = stateWith();

      // Act
      rules.takeTurn(state, const PlacePiece(0, HexCoord(0, 0)));

      // Assert
      expect(state.board.cellCount, 0);
      expect(state.tray.usedSlots, isEmpty);
    });

    test('should_refill_the_whole_tray_when_the_last_slot_is_played', () {
      // Rule: LIN-02.
      // Arrange
      final state = stateWith(usedSlots: {0, 1});

      // Act
      final result = rules.takeTurn(state, const PlacePiece(2, HexCoord(0, 0)));

      // Assert
      expect(result.events.whereType<LinesPiecePlaced>(), hasLength(1));
      expect(result.events.whereType<TrayRefilled>(), hasLength(1));
      expect(result.state.tray.pieces, hasLength(3));
      expect(result.state.tray.usedSlots, isEmpty);
    });

    test('should_keep_the_slot_empty_when_other_slots_remain', () {
      // Rule: LIN-02.
      // Arrange
      final state = stateWith(tray: [single, twoInLine, single]);

      // Act
      final result = rules.takeTurn(state, const PlacePiece(1, HexCoord(0, 0)));

      // Assert: the other pieces stay in their slots.
      expect(result.state.tray.usedSlots, {1});
      expect(
        [for (final piece in result.state.tray.pieces) piece.footprint.size],
        [1, 2, 1],
      );
      expect(result.events.whereType<TrayRefilled>(), isEmpty);
    });

    test('should_be_lost_when_no_tray_piece_fits_anywhere', () {
      // Rule: LIN-09.
      // Arrange
      final state = stateWith(
        radius: 1,
        filled: crowded,
        tray: [twoInLine, single],
        usedSlots: {1},
      );

      // Act
      final outcome = rules.evaluate(state);

      // Assert
      expect(outcome, isA<Lost>());
    });

    test('should_be_playing_when_one_tray_piece_still_fits', () {
      // Rule: LIN-09.
      // Arrange
      final state = stateWith(
        radius: 1,
        filled: crowded,
        tray: [twoInLine, single],
      );

      // Act
      final outcome = rules.evaluate(state);

      // Assert
      expect(outcome, isA<StillPlaying>());
    });

    test('should_be_playing_when_only_an_off_outline_anchor_fits', () {
      // Rule: LIN-09.
      // Arrange: a one-cell piece whose cell sits 3 steps from its anchor, so
      // on a radius-1 board every fitting anchor lies outside the outline.
      const farPiece = Piece<PieceColor>(
        ShapeCell(HexCoord(3, 0)),
        PieceColor.blue,
      );
      final state = stateWith(radius: 1, tray: [farPiece]);

      // Act
      final validation = rules.validate(
        state,
        const PlacePiece(0, HexCoord(-3, 0)),
      );
      final outcome = rules.evaluate(state);

      // Assert: validate accepts that anchor, so the match isn't lost.
      expect(validation.accepted, isTrue);
      expect(outcome, isA<StillPlaying>());
    });

    test('should_double_the_points_when_the_streak_reaches_two', () {
      // Rule: LIN-08.
      // Arrange: two nearly complete rows, r=-2 and r=2.
      final factoryRules = _factoryRules();
      final state = stateWith(
        filled: [
          const HexCoord(0, -2),
          const HexCoord(1, -2),
          const HexCoord(-2, 2),
          const HexCoord(-1, 2),
        ],
      );

      // Act
      final first = factoryRules.takeTurn(
        state,
        const PlacePiece(0, HexCoord(2, -2)),
      );
      final second = factoryRules.takeTurn(
        first.state,
        const PlacePiece(1, HexCoord(0, 2)),
      );

      // Assert: 1 + 10 = 11 at streak 1, then 11 x 2 = 22 at streak 2.
      expect(first.points, 11);
      expect(second.points, 22);
      expect(second.state.streak, 2);
    });

    test('should_score_the_same_points_when_one_move_is_taken_twice', () {
      // Rule: LIN-06, LIN-07, LIN-08.
      // Arrange: the first turn clears a row (streak 1), so the second, taken
      // twice from the same state, reaches the streak bonus each time.
      final factoryRules = _factoryRules();
      final start = stateWith(
        filled: [
          const HexCoord(0, -2),
          const HexCoord(1, -2),
          const HexCoord(-2, 2),
          const HexCoord(-1, 2),
        ],
      );
      final first = factoryRules.takeTurn(
        start,
        const PlacePiece(0, HexCoord(2, -2)),
      );
      const move = PlacePiece(1, HexCoord(0, 2));

      // Act
      final once = factoryRules.takeTurn(first.state, move);
      final again = factoryRules.takeTurn(first.state, move);

      // Assert: the policy keeps nothing between turns.
      expect(once.points, 22);
      expect(again.points, once.points);
      expect(again.state.score, once.state.score);
    });

    test('should_reset_the_streak_when_a_turn_clears_nothing', () {
      // Rule: LIN-08.
      // Arrange
      final factoryRules = _factoryRules();
      final state = stateWith(
        filled: [const HexCoord(0, -2), const HexCoord(1, -2)],
      );
      final cleared = factoryRules.takeTurn(
        state,
        const PlacePiece(0, HexCoord(2, -2)),
      );

      // Act
      final result = factoryRules.takeTurn(
        cleared.state,
        const PlacePiece(1, HexCoord(0, 0)),
      );

      // Assert
      expect(cleared.state.streak, 1);
      expect(result.state.streak, 0);
      expect(result.points, 1);
    });

    test('should_fill_the_cell_with_the_piece_color_when_it_is_placed', () {
      // Rule: LIN-03.
      // Arrange
      final state = stateWith();

      // Act
      final result = rules.takeTurn(state, const PlacePiece(0, HexCoord(0, 0)));

      // Assert
      expect(result.state.board.at(const HexCoord(0, 0)), PieceColor.red);
    });

    test('should_leave_the_next_draw_unchanged_when_a_move_is_validated', () {
      // Rule: LIN-04, LIN-11.
      // Arrange
      final state = stateWith(
        pieces: LinesPieceSource(const HexGeometry()),
        random: SeededRandom(7),
      );

      // Act
      rules.validate(state, const PlacePiece(0, HexCoord(0, 0)));

      // Assert
      expect(state.random.nextInt(1000), SeededRandom(7).nextInt(1000));
    });

    test('should_not_share_the_used_slots_when_cloned', () {
      // Rule: LIN-02.
      // Arrange
      final state = stateWith(usedSlots: {0});

      // Act
      final copy = state.clone()..tray.use(1);

      // Assert
      expect(state.tray.usedSlots, {0});
      expect(copy.tray.usedSlots, {0, 1});
    });
  });

  group('LinesRules on a square grid', () {
    // The pieces are built from square coordinates and the rules take the
    // square axes: nothing in the rules names the hexagonal grid.
    const squareSingle = Piece<PieceColor>(
      ShapeCell(FakeSquareCoord(0, 0)),
      PieceColor.red,
    );

    /// Fresh rules for each test, so no test draws from another's
    /// generator. The tray refills with square singles.
    LinesRules squareRules() =>
        LinesRules(const LinesScoring(), const FakeSquareGeometry().axes);
    final squareDomino = Piece<PieceColor>(
      ShapeComposite([
        const ShapeCell(FakeSquareCoord(0, 0)),
        const ShapeCell(FakeSquareCoord(1, 0)),
      ]),
      PieceColor.blue,
    );

    /// A [size] by [size] square board with [filled] cells and the tray
    /// [tray].
    LinesState squareState(
      int size,
      List<FakeSquareCoord> filled,
      List<Piece<PieceColor>> tray,
    ) {
      final board = Board<PieceColor>(
        ShapeComposite([
          for (var y = 0; y < size; y++)
            for (var x = 0; x < size; x++) ShapeCell(FakeSquareCoord(x, y)),
        ]),
        const FakeSquareGeometry(),
      );
      for (final coord in filled) {
        board.place(coord, PieceColor.green);
      }
      return LinesState(
        board: board,
        tray: PieceTray(tray),
        pieces: FakeRepeatingPieceSource(squareSingle),
        random: SeededRandom(1),
      );
    }

    test('should_clear_the_row_when_a_placement_completes_it', () {
      // Rule: LIN-05.
      // Arrange
      final state = squareState(
        3,
        [const FakeSquareCoord(0, 0), const FakeSquareCoord(1, 0)],
        [squareSingle, squareSingle, squareSingle],
      );

      // Act
      final result = squareRules().takeTurn(
        state,
        const PlacePiece(0, FakeSquareCoord(2, 0)),
      );

      // Assert
      expect(result.accepted, isTrue);
      expect(result.state.board.cellCount, 0);
      final cleared = result.events.whereType<LinesCleared>().single;
      expect(cleared.lineCount, 1);
      expect(cleared.cells.toSet(), {
        const FakeSquareCoord(0, 0),
        const FakeSquareCoord(1, 0),
        const FakeSquareCoord(2, 0),
      });
      expect(result.state.streak, 1);
      // 1 cell placed + 10 for one line.
      expect(result.points, 11);
    });

    test('should_clear_the_column_when_a_placement_completes_it', () {
      // Rule: LIN-05.
      // Arrange
      final state = squareState(
        3,
        [const FakeSquareCoord(1, 0), const FakeSquareCoord(1, 2)],
        [squareSingle, squareSingle, squareSingle],
      );

      // Act
      final result = squareRules().takeTurn(
        state,
        const PlacePiece(1, FakeSquareCoord(1, 1)),
      );

      // Assert
      expect(result.accepted, isTrue);
      expect(result.state.board.cellCount, 0);
      expect(result.events.whereType<LinesCleared>().single.lineCount, 1);
      expect(result.state.tray.usedSlots, {1});
    });

    test('should_clear_the_shared_cell_once_when_a_row_and_a_column_cross', () {
      // Rule: LIN-05.
      // Arrange: row 0 and column 0 are filled except for their corner.
      final state = squareState(
        3,
        [
          const FakeSquareCoord(1, 0),
          const FakeSquareCoord(2, 0),
          const FakeSquareCoord(0, 1),
          const FakeSquareCoord(0, 2),
          const FakeSquareCoord(2, 2),
        ],
        [squareSingle, squareSingle, squareSingle],
      );

      // Act
      final result = squareRules().takeTurn(
        state,
        const PlacePiece(0, FakeSquareCoord(0, 0)),
      );

      // Assert: five distinct cells leave, and only the unrelated one stays.
      final cleared = result.events.whereType<LinesCleared>().single;
      expect(cleared.lineCount, 2);
      expect(cleared.cells, hasLength(5));
      expect(result.state.board.cellCount, 1);
      expect(result.state.board.isEmpty(const FakeSquareCoord(2, 2)), isFalse);
    });

    test('should_place_a_two_cell_piece_when_both_cells_are_empty', () {
      // Rule: LIN-04.
      // Arrange
      final state = squareState(3, const [], [
        squareDomino,
        squareSingle,
        squareSingle,
      ]);

      // Act
      final result = squareRules().takeTurn(
        state,
        const PlacePiece(0, FakeSquareCoord(1, 1)),
      );

      // Assert: no line is full, so nothing clears.
      expect(result.accepted, isTrue);
      final placed = result.events.whereType<LinesPiecePlaced>().single;
      expect(placed.cells.toSet(), {
        const FakeSquareCoord(1, 1),
        const FakeSquareCoord(2, 1),
      });
      expect(result.state.board.cellCount, 2);
      expect(result.state.streak, 0);
    });

    test('should_report_the_piece_fill_when_a_piece_is_placed', () {
      // Rule: LIN-04, PAT-10.
      // Arrange
      final state = squareState(3, const [], [
        squareDomino,
        squareSingle,
        squareSingle,
      ]);

      // Act
      final result = squareRules().takeTurn(
        state,
        const PlacePiece(0, FakeSquareCoord(0, 0)),
      );

      // Assert: the event keeps the color, which the board loses when the
      // same move clears the placed cells.
      final placed = result.events.whereType<LinesPiecePlaced>().single;
      expect(placed.fill, PieceColor.blue);
    });

    test(
      'should_hand_each_event_to_its_own_visit_method_when_a_visitor_reads_the_turn',
      () {
        // Rule: PAT-10.
        // Arrange: the domino completes the row y = 0.
        final state = squareState(
          3,
          const [FakeSquareCoord(2, 0)],
          [squareDomino, squareSingle, squareSingle],
        );
        final visitor = FakeLinesEventVisitor();

        // Act: the turn's events come out typed, so each one picks its own
        // visit method without a type check.
        final result = squareRules().takeTurn(
          state,
          const PlacePiece(0, FakeSquareCoord(0, 0)),
        );
        for (final event in result.events) {
          event.accept(visitor);
        }

        // Assert
        expect(visitor.visited, ['placed', 'cleared']);
      },
    );

    test('should_reject_a_placement_when_a_cell_is_off_the_square_board', () {
      // Rule: LIN-04.
      // Arrange
      final state = squareState(3, const [], [
        squareDomino,
        squareSingle,
        squareSingle,
      ]);

      // Act
      final result = squareRules().takeTurn(
        state,
        const PlacePiece(0, FakeSquareCoord(2, 2)),
      );

      // Assert
      expect(result.accepted, isFalse);
      expect(result.state.board.cellCount, 0);
      expect(result.events, isEmpty);
    });

    test('should_end_the_game_when_no_remaining_piece_fits', () {
      // Rule: LIN-09.
      // Arrange: after the single lands at (0, 0) the empty cells are
      // (2, 0), (1, 1), (0, 2) and (2, 2), none with an empty right neighbor.
      final state = squareState(
        3,
        [
          const FakeSquareCoord(1, 0),
          const FakeSquareCoord(0, 1),
          const FakeSquareCoord(2, 1),
          const FakeSquareCoord(1, 2),
        ],
        [squareSingle, squareDomino, squareDomino],
      );

      // Act
      final result = squareRules().takeTurn(
        state,
        const PlacePiece(0, FakeSquareCoord(0, 0)),
      );

      // Assert
      expect(result.accepted, isTrue);
      expect(result.events.whereType<LinesCleared>(), isEmpty);
      expect(result.outcome, isA<Lost>());
    });

    test('should_keep_playing_when_a_remaining_piece_still_fits', () {
      // Rule: LIN-09.
      // Arrange
      final state = squareState(3, const [], [
        squareSingle,
        squareDomino,
        squareDomino,
      ]);

      // Act
      final result = squareRules().takeTurn(
        state,
        const PlacePiece(0, FakeSquareCoord(0, 0)),
      );

      // Assert
      expect(result.outcome, isA<StillPlaying>());
    });
  });
}

/// Records which visit method each event picked, in order.
final class FakeLinesEventVisitor implements ILinesEventVisitor {
  final visited = <String>[];

  @override
  void visitPiecePlaced(LinesPiecePlaced event) => visited.add('placed');

  @override
  void visitCleared(LinesCleared event) => visited.add('cleared');

  @override
  void visitTrayRefilled(TrayRefilled event) => visited.add('refilled');
}
