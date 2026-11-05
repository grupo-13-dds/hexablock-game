import 'package:domain/geometry/hex_axis.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:test/test.dart';

void main() {
  group('HexCoord', () {
    test('should_compute_s_as_minus_q_minus_r_when_coordinate_is_created', () {
      // Arrange
      const coord = HexCoord(2, -5);

      // Act
      final s = coord.s;

      // Assert
      expect(s, 3);
    });

    test('should_be_equal_and_share_hash_when_q_and_r_match', () {
      // Arrange
      const a = HexCoord(1, 2);
      const b = HexCoord(1, 2);

      // Act
      final equal = a == b;

      // Assert
      expect(equal, isTrue);
      expect(a.hashCode, b.hashCode);
    });

    test('should_add_and_subtract_coordinate_wise_when_operators_are_used', () {
      // Arrange
      const a = HexCoord(3, -1);
      const b = HexCoord(1, 4);

      // Act
      final sum = a + b;
      final difference = a - b;

      // Assert
      expect(sum, const HexCoord(4, 3));
      expect(difference, const HexCoord(2, -5));
    });

    test('should_multiply_both_axes_when_scaled', () {
      // Arrange
      const coord = HexCoord(1, -2);

      // Act
      final scaled = coord.scaled(3);

      // Assert
      expect(scaled, const HexCoord(3, -6));
    });

    test('should_return_six_neighbors_in_direction_order_when_asked', () {
      // Arrange
      const coord = HexCoord(2, 2);

      // Act
      final neighbors = coord.neighbors;

      // Assert
      expect(neighbors, hasLength(6));
      expect(neighbors.first, const HexCoord(3, 2));
      expect(neighbors.every((n) => n.distanceTo(coord) == 1), isTrue);
    });

    test('should_measure_steps_when_distance_is_taken', () {
      // Arrange
      const a = HexCoord(0, 0);
      const b = HexCoord(3, -1);

      // Act
      final distance = a.distanceTo(b);

      // Assert
      expect(distance, 3);
    });

    test('should_map_each_direction_to_the_next_when_rotated_one_step', () {
      // Arrange
      const directions = HexCoord.directions;

      // Act
      final rotated = [for (final d in directions) d.rotated(1)];

      // Assert
      for (var i = 0; i < 6; i++) {
        expect(rotated[i], directions[(i + 1) % 6]);
      }
    });

    test('should_map_each_direction_to_the_previous_when_rotated_back', () {
      // Arrange
      const directions = HexCoord.directions;

      // Act: the other way round, one step.
      final rotated = [for (final d in directions) d.rotated(-1)];

      // Assert
      for (var i = 0; i < 6; i++) {
        expect(rotated[i], directions[(i + 5) % 6]);
      }
    });

    test('should_return_the_same_coordinate_when_rotated_six_steps', () {
      // Arrange
      const coord = HexCoord(3, -2);

      // Act
      final rotated = coord.rotated(6);

      // Assert
      expect(rotated, coord);
    });

    test('should_undo_the_turn_when_rotated_by_negative_steps', () {
      // Arrange
      const coord = HexCoord(3, -2);

      // Act
      final back = coord.rotated(2).rotated(-2);

      // Assert
      expect(back, coord);
    });
  });

  group('HexAxis', () {
    test('should_have_three_pairwise_non_opposite_steps_when_standard', () {
      // Arrange
      final steps = HexAxis.values.map((a) => a.step).toList();

      // Act
      final opposites = [
        for (final a in steps)
          for (final b in steps)
            if (a + b == HexCoord.origin) a,
      ];

      // Assert
      expect(steps, hasLength(3));
      expect(opposites, isEmpty);
    });

    test('should_offer_exactly_the_three_named_axes_when_listed', () {
      // Arrange
      const expected = [HexAxis.q, HexAxis.r, HexAxis.s];

      // Act
      const all = HexAxis.values;

      // Assert
      expect(all, expected);
    });
  });
}
