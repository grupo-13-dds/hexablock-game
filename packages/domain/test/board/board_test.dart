import 'package:domain/geometry/hex_direction.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/board/board.dart';
import 'package:domain/board/i_board_iterator.dart';
import 'package:domain/contracts/i_clonable.dart';
import 'package:domain/geometry/shape_composite.dart';
import 'package:domain/geometry/hex_axis.dart';
import 'package:domain/geometry/shape_cell.dart';
import 'package:domain/geometry/hex_coord.dart';
import '../support/test_shapes.dart';
import 'package:test/test.dart';
import '../support/tag_cell.dart';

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
      expect(board[HexCoord.origin], const FakeTagCell('a'));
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

    test('should_return_removed_cell_when_removed', () {
      // Arrange
      final board = Board<FakeTagCell>(
        TestShapes.hexagon(1),
        const HexGeometry(),
      )..place(HexCoord.origin, const FakeTagCell('a'));

      // Act
      final removed = board.remove(HexCoord.origin);

      // Assert
      expect(removed, const FakeTagCell('a'));
      expect(board.isEmpty(HexCoord.origin), isTrue);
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
      expect(board[outside], isNull);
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
      copy[HexCoord.origin]!.value = 99;

      // Assert
      expect(board[HexCoord.origin]!.value, 1);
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

    test(
      'should_include_cells_and_nulls_in_axis_order_when_walking_a_line',
      () {
        // Arrange
        final board = Board<FakeTagCell>(
          TestShapes.parallelogram(3, 1),
          const HexGeometry(),
        )..place(const HexCoord(1, 0), const FakeTagCell('x'));

        // Act
        final lines = _drain(board.axisLines(const [HexAxis.q]));

        // Assert
        expect(lines, hasLength(1));
        expect(lines.first, [
          (const HexCoord(0, 0), null),
          (const HexCoord(1, 0), const FakeTagCell('x')),
          (const HexCoord(2, 0), null),
        ]);
      },
    );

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
        expect(split.map((line) => line.map((e) => e.$1).toList()), [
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

    test('should_yield_copies_when_iterators_walk_mutable_cells', () {
      // Arrange
      final board = Board<_FakeCounter>(
        TestShapes.hexagon(1),
        const HexGeometry(),
      )..place(HexCoord.origin, _FakeCounter(1));

      // Act
      final ringCell = board.ring(HexCoord.origin, 0);
      final lineIterator = board.axisLines(const [HexAxis.q]);
      ringCell.next().$2!.value = 99;
      final lineCells = <_FakeCounter>[];
      while (lineIterator.hasNext()) {
        lineCells.addAll(lineIterator.next().map((e) => e.$2).nonNulls);
      }
      lineCells.single.value = 77;

      // Assert
      expect(board[HexCoord.origin]!.value, 1);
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
      expect(ring.map((e) => e.$1), [const HexCoord(1, 0)]);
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
            (e) => HexCoord.from(e.$1).distanceTo(HexCoord.origin) == 2,
          ),
          isTrue,
        );
      },
    );

    test('should_not_see_later_changes_when_board_changes_after_iterator', () {
      // Arrange
      final board = Board<FakeTagCell>(
        TestShapes.hexagon(1),
        const HexGeometry(),
      );
      final ring = board.ring(HexCoord.origin, 0);

      // Act
      board.place(HexCoord.origin, const FakeTagCell('late'));
      final seen = _drainRing(ring);

      // Assert
      expect(seen.single.$2, isNull);
    });

    test(
      'should_not_see_later_changes_when_lines_iterator_was_created_first',
      () {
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
        expect(seen.single.every((e) => e.$2 == null), isTrue);
      },
    );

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
      expect(walked.map((e) => e.$1).toSet(), {
        for (final direction in HexDirection.values)
          HexCoord.origin + direction.step,
      });
      expect(walked, hasLength(6));
      expect(walked.where((e) => e.$2 != null), [
        (const HexCoord(1, 0), const FakeTagCell('a')),
      ]);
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
}

List<List<(ICoord, FakeTagCell?)>> _drain(
  IBoardIterator<List<(ICoord, FakeTagCell?)>> it,
) {
  final out = <List<(ICoord, FakeTagCell?)>>[];
  while (it.hasNext()) {
    out.add(it.next());
  }
  return out;
}

List<(ICoord, FakeTagCell?)> _drainRing(
  IBoardIterator<(ICoord, FakeTagCell?)> it,
) {
  final out = <(ICoord, FakeTagCell?)>[];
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
