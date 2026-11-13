import 'dart:math';

import 'package:domain/geometry/hex_axis.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/hex_direction.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:test/test.dart';

import 'fake_square_grid.dart';

/// A coordinate of some other grid, with three components.
final class _FakeCubeCoord implements ICoord {
  const _FakeCubeCoord();

  @override
  List<int> get components => const [1, 2, 3];

  @override
  ICoord operator +(ICoord other) => this;

  @override
  ICoord operator -(ICoord other) => this;

  @override
  ICoord rotated(int steps) => this;

  @override
  int compareTo(ICoord other) => 0;
}

void main() {
  group('HexCoord as an ICoord', () {
    test('should_add_and_subtract_when_the_other_is_typed_as_a_coordinate', () {
      // Rule: GEN-01.
      // Arrange
      const ICoord a = HexCoord(2, -1);
      const ICoord b = HexCoord(1, 3);

      // Act
      final sum = a + b;
      final difference = a - b;

      // Assert
      expect(sum, const HexCoord(3, 2));
      expect(difference, const HexCoord(1, -4));
    });

    test('should_refuse_the_sum_when_the_other_is_from_another_grid', () {
      // Rule: GEN-01.
      // Arrange
      const hex = HexCoord(1, 0);

      // Act
      ICoord add() => hex + const _FakeCubeCoord();

      // Assert
      expect(add, throwsArgumentError);
    });

    test('should_order_by_column_then_row_when_compared', () {
      // Rule: GEN-01.
      // Arrange
      final coords = <ICoord>[
        const HexCoord(1, 0),
        const HexCoord(0, 2),
        const HexCoord(0, -1),
      ];

      // Act
      coords.sort();

      // Assert
      expect(coords, const [HexCoord(0, -1), HexCoord(0, 2), HexCoord(1, 0)]);
    });
  });

  group('HexDirection', () {
    test('should_list_the_six_unit_steps_in_rotation_order_when_asked', () {
      // Rule: GEN-01.
      // Arrange
      const directions = HexDirection.values;

      // Act
      final rotated = [for (final d in directions) d.step.rotated(1)];

      // Assert: one step of rotation sends each direction to the next one.
      expect(directions, hasLength(6));
      expect(rotated, [
        for (var i = 0; i < 6; i++) directions[(i + 1) % 6].step,
      ]);
    });

    test('should_lie_on_one_axis_and_point_one_way_when_asked', () {
      // Rule: GEN-01.
      // Arrange
      const directions = HexDirection.values;

      // Act
      final axes = [for (final d in directions) d.axis];
      final along = [for (final d in directions) d.alongStep];

      // Assert: each axis has one direction along its step and one against.
      expect(axes, const [
        HexAxis.q,
        HexAxis.s,
        HexAxis.r,
        HexAxis.q,
        HexAxis.s,
        HexAxis.r,
      ]);
      expect(along, [true, true, false, false, false, true]);
    });
  });

  group('HexGeometry', () {
    test('should_offer_six_directions_and_three_axes_when_asked', () {
      // Rule: GEN-01.
      // Arrange
      const geometry = HexGeometry();

      // Act
      final directions = geometry.directions;
      final axes = geometry.axes;

      // Assert
      expect(directions, HexDirection.values);
      expect(axes, HexAxis.values);
    });

    test('should_read_a_text_position_as_column_and_row_when_asked', () {
      // Rule: PAT-02.
      // Arrange
      const geometry = HexGeometry();

      // Act
      final cell = geometry.cellAt(2, 1);

      // Assert
      expect(cell, const HexCoord(2, 1));
    });

    test('should_walk_the_six_cells_around_the_center_when_ring_is_one', () {
      // Rule: PAT-14.
      // Arrange
      const geometry = HexGeometry();

      // Act
      final ring = geometry.ring(const HexCoord(0, 0), 1);

      // Assert: starts south-west of the center and turns with the directions.
      expect(ring, const [
        HexCoord(-1, 1),
        HexCoord(0, 1),
        HexCoord(1, 0),
        HexCoord(1, -1),
        HexCoord(0, -1),
        HexCoord(-1, 0),
      ]);
    });

    test('should_give_only_the_center_when_ring_is_zero', () {
      // Rule: PAT-14.
      // Arrange
      const geometry = HexGeometry();

      // Act
      final ring = geometry.ring(const HexCoord(2, -1), 0);

      // Assert
      expect(ring, const [HexCoord(2, -1)]);
    });

    test('should_refuse_the_ring_when_the_distance_is_negative', () {
      // Rule: PAT-14.
      // Arrange
      const geometry = HexGeometry();

      // Act
      List<ICoord> ring() => geometry.ring(const HexCoord(0, 0), -1);

      // Assert
      expect(ring, throwsArgumentError);
    });
  });

  group('FakeSquareGeometry as an IGridGeometry on a square grid', () {
    const geometry = FakeSquareGeometry();

    test('should_have_four_directions_and_two_axes_when_asked', () {
      // Rule: GEN-01.
      // Arrange
      // Act
      final directions = geometry.directions;
      final axes = geometry.axes;

      // Assert
      expect(directions, hasLength(4));
      expect(axes, hasLength(2));
    });

    test('should_send_each_direction_to_the_next_when_turned_one_step', () {
      // Rule: GEN-01.
      // Arrange
      final directions = geometry.directions;

      // Act
      final turned = [for (final d in directions) d.step.rotated(1)];

      // Assert: the directions are in rotation order.
      for (var i = 0; i < directions.length; i++) {
        expect(turned[i], directions[(i + 1) % directions.length].step);
      }
    });

    test('should_cover_both_ways_of_each_axis_when_directions_are_read', () {
      // Rule: GEN-01.
      // Arrange
      final directions = geometry.directions;

      // Act
      final along = [for (final d in directions) d.alongStep];

      // Assert
      expect(along, [true, true, false, false]);
      for (final d in directions) {
        final onAxis = d.alongStep
            ? d.step
            : const FakeSquareCoord(0, 0) - d.step;
        expect(onAxis, d.axis.step);
      }
    });

    test('should_read_column_as_x_and_row_as_y_when_a_cell_is_asked', () {
      // Rule: GEN-01.
      // Arrange
      // Act
      final cell = geometry.cellAt(2, 5);

      // Assert
      expect(cell, const FakeSquareCoord(2, 5));
    });

    for (final (distance, size) in [(0, 1), (1, 8), (2, 16), (3, 24)]) {
      test(
        'should_have_${size}_cells_when_the_ring_is_at_distance_$distance',
        () {
          // Rule: GEN-01.
          // Arrange
          const center = FakeSquareCoord(1, -2);

          // Act
          final ring = geometry.ring(center, distance);

          // Assert
          expect(ring, hasLength(size));
          expect(ring.toSet(), hasLength(size));
          for (final cell in ring) {
            final d = cell - center;
            final chebyshev = d.components.map((c) => c.abs()).reduce(max);
            expect(chebyshev, distance);
          }
        },
      );
    }

    test('should_walk_the_outline_from_the_south_west_corner_when_ringed', () {
      // Rule: GEN-01.
      // Arrange
      const center = FakeSquareCoord(0, 0);

      // Act
      final ring = geometry.ring(center, 1);

      // Assert: east along the bottom, north up the right side, west along
      // the top, south down the left side.
      expect(ring, const [
        FakeSquareCoord(-1, -1),
        FakeSquareCoord(0, -1),
        FakeSquareCoord(1, -1),
        FakeSquareCoord(1, 0),
        FakeSquareCoord(1, 1),
        FakeSquareCoord(0, 1),
        FakeSquareCoord(-1, 1),
        FakeSquareCoord(-1, 0),
      ]);
    });

    test('should_throw_when_the_ring_distance_is_negative', () {
      // Rule: GEN-01.
      // Arrange
      void ring() => geometry.ring(const FakeSquareCoord(0, 0), -1);

      // Act
      // Assert
      expect(ring, throwsArgumentError);
    });

    test('should_be_the_identity_when_turned_four_steps_either_way', () {
      // Rule: GEN-01.
      // Arrange
      const coord = FakeSquareCoord(3, -2);

      // Act
      final forward = coord.rotated(4);
      final backward = coord.rotated(-4);
      final quarter = coord.rotated(1);

      // Assert
      expect(forward, coord);
      expect(backward, coord);
      expect(quarter, const FakeSquareCoord(2, 3));
      expect(coord.rotated(-1), coord.rotated(3));
    });

    test('should_add_subtract_and_order_when_typed_as_a_coordinate', () {
      // Rule: GEN-01.
      // Arrange
      const ICoord a = FakeSquareCoord(2, 1);
      const ICoord b = FakeSquareCoord(1, 3);

      // Act
      final sum = a + b;
      final difference = a - b;

      // Assert
      expect(sum, const FakeSquareCoord(3, 4));
      expect(difference, const FakeSquareCoord(1, -2));
      expect(a.compareTo(b), lessThan(0));
      expect(b.compareTo(a), greaterThan(0));
      expect(a.compareTo(const FakeSquareCoord(2, 1)), 0);
    });

    test('should_throw_when_a_coordinate_of_another_grid_is_combined', () {
      // Rule: GEN-01.
      // Arrange
      const square = FakeSquareCoord(1, 1);
      const cube = _FakeCubeCoord();

      // Act
      // Assert
      expect(() => square + cube, throwsArgumentError);
      expect(() => square - cube, throwsArgumentError);
      expect(() => square.compareTo(cube), throwsArgumentError);
    });
  });
}
