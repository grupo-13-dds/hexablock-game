import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/engine/i_outcome.dart';
import 'package:domain/engine/still_playing.dart';
import 'package:domain/engine/won.dart';
import 'package:domain/board/fixed_board_builder.dart';
import 'package:domain/geometry/shape_cell.dart';
import 'package:domain/geometry/shape_composite.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/piece.dart';
import 'package:domain/variants/fit/fit_level.dart';
import 'package:domain/variants/fit/star_brackets.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/shared/fixed_piece_source.dart';
import 'package:domain/engine/no_random.dart';
import 'package:domain/engine/seeded_random.dart';
import 'package:domain/variants/fit/fit_factory.dart';
import 'package:domain/variants/fit/events/fit_piece_placed.dart';
import 'package:domain/variants/fit/events/fit_slot_refilled.dart';
import 'package:domain/variants/fit/events/i_fit_event_visitor.dart';
import 'package:domain/variants/fit/fit_placement.dart';
import 'package:domain/variants/fit/fit_rules.dart';
import 'package:domain/variants/fit/fit_scoring.dart';
import 'package:domain/variants/fit/fit_state.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:test/test.dart';

import '../../support/drawn_figure.dart';

import '../../support/match_support.dart';

import '../../engine/fake_game.dart';
import '../../geometry/fake_square_grid.dart';
import 'fit_test_support.dart';

FitRules _rules() => FitRules(
  FitScoring(smallLevel().brackets, FakeMoveCounter()),
  smallLevel().id,
);

/// The starting state of [smallLevel], as the factory builds it.
FitState _start() =>
    initialStateOf(FitFactory(smallLevel(), const HexGeometry()), 1);

/// A tray smaller than [smallLevel]'s four pieces. No level has one any
/// more (FIT-04), but the rules still refill it, as Lines' tray is.
const _smallerTray = 3;

/// [smallLevel]'s start, offered through a tray of [_smallerTray] slots.
FitState _startWithSmallerTray() {
  final start = _start();
  return FitState.initial(
    board: start.board,
    pieces: FixedPieceSource(smallLevel().pieces),
    traySize: _smallerTray,
    random: const NoRandom(),
  );
}

/// Plays [moves] in order with [rules], each on the previous result.
FitState _played(FitRules rules, List<FitPlacement> moves) {
  var state = _start();
  for (final move in moves) {
    state = rules.takeTurn(state, move).state;
  }
  return state;
}

void main() {
  group('FitRules', () {
    test('should_offer_every_piece_in_order_when_a_level_starts', () {
      // Rule: FIT-03, FIT-04.
      // Arrange
      final state = _start();

      // Act
      final offered = [for (final piece in state.tray.pieces) piece.fill];

      // Assert
      expect(offered, const [PieceId(0), PieceId(1), PieceId(2), PieceId(3)]);
    });

    test('should_fill_the_cells_when_the_piece_fits_inside_the_figure', () {
      // Rule: FIT-05.
      // Arrange
      final rules = _rules();

      // Act
      final result = rules.takeTurn(_start(), solution.first);

      // Assert
      expect(result.accepted, isTrue);
      final placed = result.events.whereType<FitPiecePlaced>().single;
      expect(placed.cells, const [
        HexCoord(0, 1),
        HexCoord(1, 1),
        HexCoord(2, 1),
      ]);
      for (final cell in placed.cells) {
        expect(result.state.board.at(cell), const PieceId(0));
      }
    });

    test(
      'should_name_the_placed_piece_when_the_piece_fits_inside_the_figure',
      () {
        // Rule: PAT-10.
        // Arrange
        final rules = _rules();

        // Act
        final result = rules.takeTurn(_start(), solution.first);

        // Assert
        final placed = result.events.whereType<FitPiecePlaced>().single;
        expect(placed.piece, const PieceId(0));
      },
    );

    test('should_reject_and_change_nothing_when_a_cell_is_outside', () {
      // Rule: FIT-05.
      // Arrange
      final state = _start();

      // Act
      final result = _rules().takeTurn(
        state,
        const FitPlacement(0, HexCoord(1, 1)),
      );

      // Assert
      expect(result.accepted, isFalse);
      expect(result.reason, 'HexCoord(3, 1) is outside the board');
      expect(result.state, same(state));
      expect(state.board.cellCount, 0);
    });

    test('should_reject_when_a_cell_is_already_covered', () {
      // Rule: FIT-05.
      // Arrange
      final rules = _rules();
      final state = _played(rules, [solution.first]);

      // Act
      final result = rules.takeTurn(
        state,
        const FitPlacement(1, HexCoord(0, 1)),
      );

      // Assert
      expect(result.accepted, isFalse);
      expect(result.reason, 'HexCoord(0, 1) is already filled');
    });

    test('should_place_the_turned_piece_when_the_move_carries_a_rotation', () {
      // Rule: FIT-06.
      // Arrange
      final rules = _rules();

      // Act: the line of 2, turned 180°, covers its anchor and the cell to
      // its left.
      final result = rules.takeTurn(
        _start(),
        const FitPlacement(1, HexCoord(2, 0), rotation: 3),
      );

      // Assert
      expect(result.accepted, isTrue);
      expect(result.state.board.at(const HexCoord(2, 0)), const PieceId(1));
      expect(result.state.board.at(const HexCoord(1, 0)), const PieceId(1));
    });

    test('should_turn_the_other_way_when_the_rotation_is_negative', () {
      // Rule: FIT-06.
      // Arrange
      final rules = _rules();

      // Act: the line of 2 turned one step right covers its anchor and the
      // cell down and to the right of it.
      final result = rules.takeTurn(
        _start(),
        const FitPlacement(1, HexCoord(1, 0), rotation: -1),
      );

      // Assert
      expect(result.accepted, isTrue);
      expect(result.state.board.at(const HexCoord(1, 0)), const PieceId(1));
      expect(result.state.board.at(const HexCoord(1, 1)), const PieceId(1));
    });

    test('should_refill_the_slot_at_once_when_a_smaller_tray_is_played', () {
      // Rule: FIT-04.
      // Arrange
      final rules = _rules();

      // Act
      final state = rules.takeTurn(_startWithSmallerTray(), solution[2]).state;

      // Assert
      expect(state.tray[2].fill, const PieceId(3));
      expect(state.tray[0].fill, const PieceId(0));
    });

    test('should_report_the_refilled_slot_when_a_smaller_tray_is_played', () {
      // Rule: FIT-04, PAT-10.
      // Arrange
      final state = _startWithSmallerTray();

      // Act
      final result = _rules().takeTurn(state, solution[2]);

      // Assert
      final refilled = result.events.whereType<FitSlotRefilled>().single;
      expect(refilled.slot, 2);
    });

    test(
      'should_hand_each_event_to_its_own_visit_method_when_a_visitor_reads_the_turn',
      () {
        // Rule: PAT-10.
        // Arrange: a smaller tray, so the turn also refills a slot.
        final state = _startWithSmallerTray();
        final visitor = FakeFitEventVisitor();

        // Act
        final result = _rules().takeTurn(state, solution[2]);
        for (final event in result.events) {
          event.accept(visitor);
        }

        // Assert
        expect(visitor.visited, ['placed', 'refilled']);
      },
    );

    test('should_leave_the_slot_empty_when_its_piece_is_placed', () {
      // Rule: FIT-04.
      // Arrange
      final rules = _rules();

      // Act
      final state = _played(rules, solution.sublist(0, 3));

      // Assert: the last piece is still offered in its own slot.
      expect(state.tray.usedSlots, {0, 1, 2});
      expect(state.tray[3].fill, const PieceId(3));
    });

    test('should_reject_when_the_slot_is_empty', () {
      // Rule: FIT-04.
      // Arrange
      final rules = _rules();
      final emptied = _played(rules, solution.sublist(0, 3));

      // Act
      final result = rules.takeTurn(
        emptied,
        const FitPlacement(1, HexCoord(1, 2)),
      );

      // Assert
      expect(result.accepted, isFalse);
      expect(result.reason, 'slot 1 is empty');
    });

    test('should_report_playing_when_not_every_piece_is_placed', () {
      // Rule: FIT-07, FIT-08.
      // Arrange
      final rules = _rules();

      // Act
      final outcomes = [
        for (var n = 0; n < solution.length; n++)
          rules.evaluate(_played(rules, solution.sublist(0, n))),
      ];

      // Assert
      expect(outcomes, everyElement(isA<StillPlaying>()));
    });

    test('should_report_won_when_every_piece_is_placed', () {
      // Rule: FIT-07.
      // Arrange
      final rules = _rules();

      // Act
      final state = _played(rules, solution);

      // Assert
      expect(rules.evaluate(state), isA<Won>());
      expect(state.board.emptyCoords, isEmpty);
    });

    test(
      'should_leave_the_next_draw_unchanged_when_a_placement_is_validated',
      () {
        // Rule: FIT-05.
        // Arrange: a state with a real generator, so a draw would show.
        final rules = _rules();
        final start = _start();
        final state = FitState.initial(
          board: start.board,
          pieces: FixedPieceSource(smallLevel().pieces),
          traySize: _smallerTray,
          random: SeededRandom(7),
        );

        // Act
        rules.validate(state, solution.first);

        // Assert
        expect(state.random.nextInt(1000), SeededRandom(7).nextInt(1000));
      },
    );

    test('should_offer_a_shorter_tray_when_the_level_has_fewer_pieces', () {
      // Rule: FIT-04.
      // Arrange
      final start = _start();
      final twoPieces = FixedPieceSource([start.tray[0], start.tray[1]]);

      // Act
      final state = FitState.initial(
        board: start.board,
        pieces: twoPieces,
        traySize: _smallerTray,
        random: SeededRandom(1),
      );

      // Assert
      expect(state.tray.pieces, hasLength(2));
      expect(state.tray.usedSlots, isEmpty);
      expect(state.isComplete, isFalse);
    });

    test(
      'should_refuse_a_slot_past_the_tray_when_the_level_has_fewer_pieces',
      () {
        // Rule: FIT-04.
        // Arrange: a level of two pieces has a tray of two slots.
        final start = _start();
        final state = FitState.initial(
          board: start.board,
          pieces: FixedPieceSource([start.tray[0], start.tray[1]]),
          traySize: _smallerTray,
          random: SeededRandom(1),
        );

        // Act
        final result = _rules().takeTurn(
          state,
          const FitPlacement(2, HexCoord(1, 2)),
        );

        // Assert
        expect(result.accepted, isFalse);
        expect(result.reason, 'slot 2 is not in the tray');
        expect(state.board.cellCount, start.board.cellCount);
      },
    );

    test('should_not_share_the_used_slots_when_cloned', () {
      // Rule: FIT-04.
      // Arrange
      final rules = _rules();
      final state = _played(rules, solution.sublist(0, 3));

      // Act
      final copy = state.clone()..tray.refill(1, state.tray[1]);

      // Assert
      expect(state.tray.usedSlots, {0, 1, 2});
      expect(copy.tray.usedSlots, {0, 2});
    });
  });

  group('FitRules on a square grid', () {
    // A 3 by 2 rectangle, built from text with the square geometry.
    const figure = '''
      . . .
      . . .
    ''';
    Piece<PieceId> domino(int id) => Piece<PieceId>(
      ShapeComposite([
        const ShapeCell(FakeSquareCoord(0, 0)),
        const ShapeCell(FakeSquareCoord(1, 0)),
      ]),
      PieceId(id),
    );
    final level = FitLevel(
      id: LevelId('square-1'),
      figure: drawnCells(const FakeSquareGeometry(), figure),
      pieces: [domino(0), domino(1), domino(2)],
      brackets: StarBrackets(
        minimumMoves: 3,
        secondMoveLimit: 5,
        firstTimeLimit: const Duration(seconds: 30),
        secondTimeLimit: const Duration(seconds: 60),
      ),
    );

    /// Fresh rules, counter and generator for each match; a test that plays
    /// several moves binds one match for all of them.
    FitRules rules() =>
        FitRules(FitScoring(level.brackets, FakeMoveCounter()), level.id);

    FitState start() => FitState.initial(
      board: FixedBoardBuilder<PieceId>(
        const FakeSquareGeometry(),
        level.figure,
      ).build(),
      pieces: FixedPieceSource<Piece<PieceId>>(level.pieces),
      traySize: _smallerTray,
      random: SeededRandom(1),
    );

    // The three placements that fill the rectangle: a horizontal domino on
    // the bottom row, a domino turned one 90-degree step standing on the
    // right column, and a horizontal domino on the top row.
    const moves = [
      FitPlacement(0, FakeSquareCoord(0, 0)),
      FitPlacement(1, FakeSquareCoord(2, 0), rotation: 1),
      FitPlacement(2, FakeSquareCoord(0, 1)),
    ];

    test('should_build_the_figure_from_text_when_the_grid_is_square', () {
      // Rule: FIT-01.
      // Arrange
      // Act
      final state = start();

      // Assert
      expect(state.board.outline.size, 6);
      expect(state.board.cellCount, 0);
      expect(state.tray.pieces, hasLength(3));
    });

    test('should_fill_the_cells_when_a_piece_fits_inside_the_figure', () {
      // Rule: FIT-05.
      // Arrange
      final state = start();

      // Act
      final result = rules().takeTurn(state, moves[0]);

      // Assert
      expect(result.accepted, isTrue);
      final placed = result.events.whereType<FitPiecePlaced>().single;
      expect(placed.cells, const [
        FakeSquareCoord(0, 0),
        FakeSquareCoord(1, 0),
      ]);
      for (final cell in placed.cells) {
        expect(result.state.board.at(cell), const PieceId(0));
      }
      expect(result.outcome, isA<StillPlaying>());
    });

    test('should_turn_the_piece_a_quarter_when_it_is_placed_rotated', () {
      // Rule: FIT-06.
      // Arrange
      final state = start();

      // Act
      final result = rules().takeTurn(state, moves[1]);

      // Assert: the horizontal domino stands on the right column.
      expect(result.accepted, isTrue);
      final placed = result.events.whereType<FitPiecePlaced>().single;
      expect(placed.cells.toSet(), {
        const FakeSquareCoord(2, 0),
        const FakeSquareCoord(2, 1),
      });
    });

    test('should_place_the_piece_unturned_when_rotated_four_quarter_turns', () {
      // Rule: FIT-06.
      // Arrange
      final state = start();

      // Act
      final result = rules().takeTurn(
        state,
        const FitPlacement(0, FakeSquareCoord(0, 0), rotation: 4),
      );

      // Assert
      final placed = result.events.whereType<FitPiecePlaced>().single;
      expect(placed.cells, const [
        FakeSquareCoord(0, 0),
        FakeSquareCoord(1, 0),
      ]);
    });

    test('should_reject_the_placement_when_a_cell_is_off_the_figure', () {
      // Rule: FIT-05.
      // Arrange
      final state = start();

      // Act
      final result = rules().takeTurn(
        state,
        const FitPlacement(0, FakeSquareCoord(2, 0)),
      );

      // Assert
      expect(result.accepted, isFalse);
      expect(result.state.board.cellCount, 0);
      expect(result.events, isEmpty);
    });

    test('should_reject_the_placement_when_a_cell_is_already_filled', () {
      // Rule: FIT-05.
      // Arrange: one match, so both placements share its rules.
      final match = rules();
      final afterFirst = match.takeTurn(start(), moves[0]).state;

      // Act
      final result = match.takeTurn(
        afterFirst,
        const FitPlacement(1, FakeSquareCoord(1, 0)),
      );

      // Assert
      expect(result.accepted, isFalse);
      expect(result.state.board.cellCount, 2);
    });

    test('should_win_when_every_piece_is_placed_and_the_figure_is_full', () {
      // Rule: FIT-07.
      // Arrange: one match, so every placement shares its rules, counter
      // and generator.
      final match = rules();
      var state = start();
      final outcomes = <IOutcome>[];
      final points = <int>[];

      // Act
      for (final move in moves) {
        final result = match.takeTurn(state, move);
        state = result.state;
        outcomes.add(result.outcome);
        points.add(result.points);
      }

      // Assert: the level is won exactly on the last placement, which earns
      // the stars (3: it took the minimum of 3 moves).
      expect(outcomes, [isA<StillPlaying>(), isA<StillPlaying>(), isA<Won>()]);
      expect(points, [0, 0, 3]);
      expect(state.board.cellCount, 6);
      expect(state.board.emptyCoords, isEmpty);
      expect(state.isComplete, isTrue);
      expect(state.score, 3);
    });
  });
}

/// Records which visit method each event called, in order.
final class FakeFitEventVisitor implements IFitEventVisitor {
  final visited = <String>[];

  @override
  void visitPiecePlaced(FitPiecePlaced event) => visited.add('placed');

  @override
  void visitSlotRefilled(FitSlotRefilled event) => visited.add('refilled');
}
