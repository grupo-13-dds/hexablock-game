import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/variants/lines/lines_cleared.dart';
import 'package:domain/variants/lines/lines_scoring.dart';
import 'package:domain/variants/lines/piece_placed.dart';
import 'package:test/test.dart';

import 'lines_helpers.dart';

void main() {
  final before = stateWith();
  final after = stateWith();
  const threeCells = [HexCoord(0, 0), HexCoord(1, 0), HexCoord(2, 0)];

  group('LinesScoring', () {
    test('should_score_zero_when_there_are_no_events', () {
      // Rule: LIN-06.
      // Arrange
      final scoring = const LinesScoring();

      // Act
      final points = scoring.pointsFor(before, after, []);

      // Assert
      expect(points, 0);
    });

    test('should_score_the_cells_placed_when_no_line_is_cleared', () {
      // Rule: LIN-06.
      // Arrange
      final scoring = const LinesScoring();

      // Act
      final points = scoring.pointsFor(before, after, [
        const PiecePlaced(0, threeCells),
      ]);

      // Assert
      expect(points, 3);
    });

    test('should_add_the_line_bonus_when_one_line_is_cleared', () {
      // Rule: LIN-07.
      // Arrange
      final scoring = const LinesScoring();

      // Act
      final points = scoring.pointsFor(before, after, [
        const PiecePlaced(0, threeCells),
        const LinesCleared(1, threeCells),
      ]);

      // Assert: 3 cells + 1 line x 10 x 1 = 13.
      expect(points, 13);
    });

    test('should_multiply_the_bonus_by_the_line_count_when_lines_combo', () {
      // Rule: LIN-07.
      // Arrange
      final scoring = const LinesScoring();

      // Act
      final points = scoring.pointsFor(before, after, [
        const PiecePlaced(0, threeCells),
        const LinesCleared(3, threeCells),
      ]);

      // Assert: 3 cells + 3 lines x 10 x 3 = 93.
      expect(points, 93);
    });

    test('should_use_the_given_points_when_they_differ_from_default', () {
      // Rule: LIN-06, LIN-07.
      // Arrange
      final scoring = const LinesScoring(pointsPerCell: 2, pointsPerLine: 5);

      // Act
      final points = scoring.pointsFor(before, after, [
        const PiecePlaced(0, threeCells),
        const LinesCleared(2, threeCells),
      ]);

      // Assert: 3 x 2 + 2 x 5 x 2 = 26.
      expect(points, 26);
    });
  });
}
