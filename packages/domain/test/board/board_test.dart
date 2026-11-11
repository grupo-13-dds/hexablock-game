import 'package:domain/geometry/hex_direction.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/board/board.dart';
import 'package:domain/board/fixed_board_builder.dart';
import 'package:domain/board/i_board_iterator.dart';
import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/geometry/shape_composite.dart';
import 'package:domain/geometry/hex_axis.dart';
import 'package:domain/geometry/shape_cell.dart';
import 'package:domain/geometry/hex_coord.dart';
import '../support/test_shapes.dart';
import 'package:test/test.dart';
import '../support/tag_cell.dart';
import '../geometry/fake_square_grid.dart';

/// A mutable fake cell, so cloning can be observed.
final class _FakeCounter implements IClonable<_FakeCounter> {
  _FakeCounter(this.value);
  int value;

  @override
  _FakeCounter clone() => _FakeCounter(value);
}

void main() {
  group('Board', () {
    test('should_store_and_return_cell_when_placed_inside_outline', () {
      // Arrange
      final board = Board<FakeTagCell>(
        TestShapes.hexagon(1),
        const HexGeometry(),
      );

      // Act
      board.place(HexCoord.origin, const FakeTagCell('a'));

      // Assert
      expect(board.at(HexCoord.origin), const FakeTagCell('a'));
      expect(board.cellCount, 1);
      expect(board.isEmpty(HexCoord.origin), isFalse);
    });

    test('should_throw_argument_error_when_placed_outside_outline', () {
      // Arrange
      final board = Board<FakeTagCell>(
        TestShapes.hexagon(1),
        const HexGeometry(),
      );

      // Act / Assert
      expect(
        () => board.place(const HexCoord(5, 5), const FakeTagCell('a')),
        throwsArgumentError,
      );
    });

    test('should_empty_the_position_when_its_cell_is_removed', () {
      // Arrange
      final board = Board<FakeTagCell>(
        TestShapes.hexagon(1),
        const HexGeometry(),
      )..place(HexCoord.origin, const FakeTagCell('a'));

      // Act
      board
        ..remove(HexCoord.origin)
        ..remove(HexCoord.origin);

      // Assert: removing again changes nothing.
      expect(board.isEmpty(HexCoord.origin), isTrue);
      expect(board.cellCount, 0);
    });

    test('should_give_the_cell_when_the_position_holds_one', () {
      // Rule: GEN-01.
      // Arrange
      final board = Board<FakeTagCell>(
        TestShapes.hexagon(1),
        const HexGeometry(),
      )..place(HexCoord.origin, const FakeTagCell('a'));

      // Act
      final cell = board.at(HexCoord.origin);

      // Assert
      expect(cell, const FakeTagCell('a'));
    });

    test('should_throw_state_error_when_reading_an_empty_position', () {
      // Rule: GEN-01.
      // Arrange
      final board = Board<FakeTagCell>(
        TestShapes.hexagon(1),
        const HexGeometry(),
      );

      // Act
      FakeTagCell read() => board.at(HexCoord.origin);

      // Assert: a caller asks isEmpty first; there is no null to give.
      expect(board.isEmpty(HexCoord.origin), isTrue);
      expect(read, throwsStateError);
    });

    test(
      'should_list_unplaced_outline_coordinates_when_asking_empty_coords',
      () {
        // Arrange
        final board = Board<FakeTagCell>(
          TestShapes.hexagon(1),
          const HexGeometry(),
        )..place(HexCoord.origin, const FakeTagCell('a'));

        // Act
        final empty = board.emptyCoords;

        // Assert
        expect(empty, hasLength(6));
        expect(empty, isNot(contains(HexCoord.origin)));
      },
    );

    test('should_not_be_empty_nor_contained_when_coordinate_is_outside', () {
      // Arrange
      final board = Board<FakeTagCell>(
        TestShapes.hexagon(1),
        const HexGeometry(),
      );

      // Act
      final outside = const HexCoord(9, 9);

      // Assert
      expect(board.contains(outside), isFalse);
      expect(board.isEmpty(outside), isFalse);
      expect(() => board.at(outside), throwsStateError);
    });

    test('should_not_affect_original_when_clone_is_changed', () {
      // Arrange
      final board = Board<FakeTagCell>(
        TestShapes.hexagon(1),
        const HexGeometry(),
      )..place(HexCoord.origin, const FakeTagCell('a'));

      // Act
      final copy = board.clone()
        ..place(const HexCoord(1, 0), const FakeTagCell('b'));

      // Assert
      expect(board.cellCount, 1);
      expect(copy.cellCount, 2);
    });

    test('should_clone_clonable_cells_when_board_is_cloned', () {
      // Arrange
      final board = Board<_FakeCounter>(
        TestShapes.hexagon(1),
        const HexGeometry(),
      )..place(HexCoord.origin, _FakeCounter(1));

      // Act
      final copy = board.clone();
      copy.at(HexCoord.origin).value = 99;

      // Assert
      expect(board.at(HexCoord.origin).value, 1);
    });

    test('should_copy_the_outline_when_board_is_cloned', () {
      // Arrange
      final board = Board<FakeTagCell>(
        TestShapes.hexagon(1),
        const HexGeometry(),
      );

      // Act
      final copy = board.clone();

      // Assert
      expect(copy.outline.cells, board.outline.cells);
      expect(identical(copy.outline, board.outline), isFalse);
    });

    test('should_yield_27_lines_when_walking_hexagon_of_radius_4', () {
      // Arrange
      final board = Board<FakeTagCell>(
        TestShapes.hexagon(4),
        const HexGeometry(),
      );

      // Act
      final lines = _drain(board.axisLines(HexAxis.values));

      // Assert
      expect(lines, hasLength(27));
    });

    test('should_yield_9_lines_when_walking_one_axis_of_radius_4', () {
      // Arrange
      final board = Board<FakeTagCell>(
        TestShapes.hexagon(4),
        const HexGeometry(),
      );

      // Act
      final lines = _drain(board.axisLines(const [HexAxis.q]));

      // Assert
      expect(lines, hasLength(9));
    });

    test('should_list_the_positions_in_axis_order_when_walking_a_line', () {
      // Arrange
      final board = Board<FakeTagCell>(
        TestShapes.parallelogram(3, 1),
        const HexGeometry(),
      )..place(const HexCoord(1, 0), const FakeTagCell('x'));

      // Act
      final lines = _drain(board.axisLines(const [HexAxis.q]));

      // Assert
      expect(lines, hasLength(1));
      expect(lines.first, const [
        HexCoord(0, 0),
        HexCoord(1, 0),
        HexCoord(2, 0),
      ]);
      expect(
        [for (final at in lines.first) board.isEmpty(at)],
        [true, false, true],
      );
    });

    test(
      'should_split_runs_into_separate_lines_when_outline_is_not_convex',
      () {
        // Arrange
        final board = Board<FakeTagCell>(
          TestShapes.parallelogram(5, 1),
          const HexGeometry(),
        );
        final holed = Board<FakeTagCell>(_withHole(), const HexGeometry());

        // Act
        final full = _drain(board.axisLines(const [HexAxis.q]));
        final split = _drain(holed.axisLines(const [HexAxis.q]));

        // Assert
        expect(full, hasLength(1));
        expect(split, [
          [const HexCoord(0, 0), const HexCoord(1, 0)],
          [const HexCoord(3, 0), const HexCoord(4, 0)],
        ]);
      },
    );

    test('should_throw_argument_error_when_ring_distance_is_negative', () {
      // Arrange
      final board = Board<FakeTagCell>(
        TestShapes.hexagon(2),
        const HexGeometry(),
      );

      // Act / Assert
      expect(() => board.ring(HexCoord.origin, -1), throwsArgumentError);
    });

    test('should_yield_six_cells_when_ring_is_around_an_interior_cell', () {
      // Arrange
      final board = Board<FakeTagCell>(
        TestShapes.hexagon(2),
        const HexGeometry(),
      );

      // Act
      final ring = _drainRing(board.ring(HexCoord.origin, 1));

      // Assert
      expect(ring, hasLength(6));
    });

    test('should_yield_fewer_cells_when_ring_is_around_an_edge_cell', () {
      // Arrange
      final board = Board<FakeTagCell>(
        TestShapes.hexagon(2),
        const HexGeometry(),
      );

      // Act
      final ring = _drainRing(board.ring(const HexCoord(2, 0), 1));

      // Assert
      expect(ring.length, lessThan(6));
      expect(ring.length, 3);
    });

    test('should_yield_only_the_center_when_ring_distance_is_zero', () {
      // Arrange
      final board = Board<FakeTagCell>(
        TestShapes.hexagon(2),
        const HexGeometry(),
      );

      // Act
      final ring = _drainRing(board.ring(const HexCoord(1, 0), 0));

      // Assert
      expect(ring, [const HexCoord(1, 0)]);
    });

    test(
      'should_yield_ring_of_twelve_when_distance_is_two_inside_radius_3',
      () {
        // Arrange
        final board = Board<FakeTagCell>(
          TestShapes.hexagon(3),
          const HexGeometry(),
        );

        // Act
        final ring = _drainRing(board.ring(HexCoord.origin, 2));

        // Assert
        expect(ring, hasLength(12));
        expect(
          ring.every(
            (at) => HexCoord.from(at).distanceTo(HexCoord.origin) == 2,
          ),
          isTrue,
        );
      },
    );

    test('should_walk_the_same_positions_when_the_board_changes_mid_walk', () {
      // Rule: PAT-14.
      // Arrange
      final board = Board<FakeTagCell>(
        TestShapes.hexagon(1),
        const HexGeometry(),
      );
      final ring = board.ring(HexCoord.origin, 0);

      // Act
      board.place(HexCoord.origin, const FakeTagCell('late'));
      final seen = _drainRing(ring);

      // Assert: the walk is unchanged; the board answers what is there now.
      expect(seen, [HexCoord.origin]);
      expect(board.at(seen.single), const FakeTagCell('late'));
    });

    test('should_walk_the_same_lines_when_the_board_changes_mid_walk', () {
      // Arrange
      final board = Board<FakeTagCell>(
        TestShapes.parallelogram(2, 1),
        const HexGeometry(),
      );
      final lines = board.axisLines(const [HexAxis.q]);

      // Act
      board.place(const HexCoord(0, 0), const FakeTagCell('late'));
      final seen = _drain(lines);

      // Assert
      expect(seen, const [
        [HexCoord(0, 0), HexCoord(1, 0)],
      ]);
    });

    test(
      'should_throw_state_error_when_next_is_called_after_the_last_cell',
      () {
        // Rule: PAT-14.
        // Arrange
        final board = Board<FakeTagCell>(
          TestShapes.hexagon(1),
          const HexGeometry(),
        );
        final ring = board.ring(HexCoord.origin, 0)..next();

        // Act / Assert
        expect(ring.next, throwsStateError);
      },
    );

    test(
      'should_throw_state_error_when_next_is_called_after_the_last_line',
      () {
        // Rule: PAT-14.
        // Arrange: a 2-by-1 parallelogram has a single line along q.
        final board = Board<FakeTagCell>(
          TestShapes.parallelogram(2, 1),
          const HexGeometry(),
        );
        final lines = board.axisLines(const [HexAxis.q])..next();

        // Act / Assert
        expect(lines.hasNext(), isFalse);
        expect(lines.next, throwsStateError);
      },
    );

    test('should_have_next_until_every_cell_was_taken_when_walking_a_ring', () {
      // Rule: PAT-14.
      // Arrange
      final board = Board<FakeTagCell>(
        TestShapes.hexagon(1),
        const HexGeometry(),
      )..place(const HexCoord(1, 0), const FakeTagCell('a'));
      final ring = board.ring(HexCoord.origin, 1);

      // Act
      final seen = <bool>[];
      for (var i = 0; i < 6; i++) {
        seen.add(ring.hasNext());
        ring.next();
      }

      // Assert
      expect(seen, everyElement(isTrue));
      expect(ring.hasNext(), isFalse);
    });

    test('should_return_each_cell_once_when_next_is_called_while_has_next', () {
      // Rule: PAT-14.
      // Arrange
      final board = Board<FakeTagCell>(
        TestShapes.hexagon(2),
        const HexGeometry(),
      )..place(const HexCoord(1, 0), const FakeTagCell('a'));
      final ring = board.ring(HexCoord.origin, 1);

      // Act
      final walked = _drainRing(ring);

      // Assert
      expect(walked.toSet(), {
        for (final direction in HexDirection.values)
          HexCoord.origin + direction.step,
      });
      expect(walked, hasLength(6));
      expect(walked.where((at) => !board.isEmpty(at)), [const HexCoord(1, 0)]);
    });

    test('should_have_no_next_when_the_outline_has_no_cell_on_the_ring', () {
      // Rule: PAT-14.
      // Arrange
      final board = Board<FakeTagCell>(
        TestShapes.hexagon(0),
        const HexGeometry(),
      );

      // Act
      final ring = board.ring(HexCoord.origin, 1);

      // Assert
      expect(ring.hasNext(), isFalse);
    });
  });

  group('Board on a square grid', () {
    const geometry = FakeSquareGeometry();
    FakeTagCell parse(String token) => FakeTagCell(token);

    test(
      'should_place_every_token_on_its_square_cell_when_built_from_text',
      () {
        // Rule: GEN-01.
        // Arrange
        const layout = '''
        a b c
        d . f
        g h i
      ''';

        // Act
        final board = FixedBoardBuilder<FakeTagCell>(
          geometry,
          parse,
          layout,
        ).build();

        // Assert
        expect(board.outline.size, 9);
        expect(board.cellCount, 8);
        expect(board.at(const FakeSquareCoord(0, 0)), const FakeTagCell('a'));
        expect(board.at(const FakeSquareCoord(2, 1)), const FakeTagCell('f'));
        expect(board.at(const FakeSquareCoord(1, 2)), const FakeTagCell('h'));
        expect(board.isEmpty(const FakeSquareCoord(1, 1)), isTrue);
      },
    );

    test('should_walk_rows_and_columns_when_both_axes_are_iterated', () {
      // Rule: GEN-01.
      // Arrange
      final board = FixedBoardBuilder<FakeTagCell>(
        geometry,
        parse,
        'a b c\nd e f',
      ).build();

      // Act
      final rows = _drain(board.axisLines([FakeSquareAxis.horizontal]));
      final columns = _drain(board.axisLines([FakeSquareAxis.vertical]));

      // Assert
      expect(rows, const [
        [FakeSquareCoord(0, 0), FakeSquareCoord(1, 0), FakeSquareCoord(2, 0)],
        [FakeSquareCoord(0, 1), FakeSquareCoord(1, 1), FakeSquareCoord(2, 1)],
      ]);
      expect(columns, const [
        [FakeSquareCoord(0, 0), FakeSquareCoord(0, 1)],
        [FakeSquareCoord(1, 0), FakeSquareCoord(1, 1)],
        [FakeSquareCoord(2, 0), FakeSquareCoord(2, 1)],
      ]);
    });

    test('should_split_a_line_in_two_when_a_hole_interrupts_it', () {
      // Rule: GEN-01.
      // Arrange
      final board = FixedBoardBuilder<FakeTagCell>(
        geometry,
        parse,
        'a b c\nd - f\ng h i',
      ).build();

      // Act
      final rows = _drain(board.axisLines([FakeSquareAxis.horizontal]));

      // Assert
      expect(rows, const [
        [FakeSquareCoord(0, 0), FakeSquareCoord(1, 0), FakeSquareCoord(2, 0)],
        [FakeSquareCoord(0, 1)],
        [FakeSquareCoord(2, 1)],
        [FakeSquareCoord(0, 2), FakeSquareCoord(1, 2), FakeSquareCoord(2, 2)],
      ]);
    });

    test('should_walk_the_eight_neighbors_when_the_ring_is_at_distance_1', () {
      // Rule: GEN-01.
      // Arrange
      final board = FixedBoardBuilder<FakeTagCell>(
        geometry,
        parse,
        'a b c\nd e f\ng h i',
      ).build();

      // Act
      final ring = _drainRing(board.ring(const FakeSquareCoord(1, 1), 1));

      // Assert
      expect(ring, const [
        FakeSquareCoord(0, 0),
        FakeSquareCoord(1, 0),
        FakeSquareCoord(2, 0),
        FakeSquareCoord(2, 1),
        FakeSquareCoord(2, 2),
        FakeSquareCoord(1, 2),
        FakeSquareCoord(0, 2),
        FakeSquareCoord(0, 1),
      ]);
    });

    test('should_skip_cells_outside_the_outline_when_the_ring_overhangs', () {
      // Rule: GEN-01.
      // Arrange
      final board = FixedBoardBuilder<FakeTagCell>(
        geometry,
        parse,
        'a b c\nd e f\ng h i',
      ).build();

      // Act
      final ring = _drainRing(board.ring(const FakeSquareCoord(0, 0), 1));

      // Assert
      expect(ring, const [
        FakeSquareCoord(1, 0),
        FakeSquareCoord(1, 1),
        FakeSquareCoord(0, 1),
      ]);
    });

    test('should_copy_the_cells_when_a_square_board_is_cloned', () {
      // Rule: GEN-01.
      // Arrange
      final board = FixedBoardBuilder<FakeTagCell>(
        geometry,
        parse,
        'a b\nc d',
      ).build();

      // Act
      final copy = board.clone()..remove(const FakeSquareCoord(0, 0));

      // Assert
      expect(board.cellCount, 4);
      expect(copy.cellCount, 3);
      expect(
        _drainRing(copy.ring(const FakeSquareCoord(0, 0), 1)),
        hasLength(3),
      );
    });

    test('should_refuse_a_cell_when_it_is_outside_the_square_outline', () {
      // Rule: GEN-01.
      // Arrange
      final board = FixedBoardBuilder<FakeTagCell>(
        geometry,
        parse,
        'a b\nc d',
      ).build();

      // Act
      void place() =>
          board.place(const FakeSquareCoord(2, 0), const FakeTagCell('x'));

      // Assert
      expect(place, throwsArgumentError);
      expect(board.cellCount, 4);
    });
  });
}

List<List<ICoord>> _drain(IBoardIterator<List<ICoord>> it) {
  final out = <List<ICoord>>[];
  while (it.hasNext()) {
    out.add(it.next());
  }
  return out;
}

List<ICoord> _drainRing(IBoardIterator<ICoord> it) {
  final out = <ICoord>[];
  while (it.hasNext()) {
    out.add(it.next());
  }
  return out;
}

/// A row of five cells along q with the middle one missing.
ShapeComposite _withHole() => ShapeComposite([
  const ShapeCell(HexCoord(0, 0)),
  const ShapeCell(HexCoord(1, 0)),
  const ShapeCell(HexCoord(3, 0)),
  const ShapeCell(HexCoord(4, 0)),
]);
