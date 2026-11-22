import 'package:domain/variants/lines/lines_scoring.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/lines_turn.dart';
import 'package:test/test.dart';

import 'lines_helpers.dart';

/// A state after a turn that placed [cells] cells and cleared [lines] lines
/// together.
LinesState _after({int cells = 0, int lines = 0}) =>
    stateWith()..lastTurn = LinesTurn(cellsPlaced: cells, linesCleared: lines);

void main() {
  final before = stateWith();

  group('LinesScoring', () {
    test('should_score_zero_when_the_turn_did_nothing', () {
      // Rule: LIN-06.
      // Arrange
      const scoring = LinesScoring();

      // Act
      final points = scoring.pointsFor(before, _after());

      // Assert
      expect(points, 0);
    });

    test('should_score_the_cells_placed_when_no_line_is_cleared', () {
      // Rule: LIN-06.
      // Arrange
      const scoring = LinesScoring();

      // Act
      final points = scoring.pointsFor(before, _after(cells: 3));

      // Assert
      expect(points, 3);
    });

    test('should_add_the_line_bonus_when_one_line_is_cleared', () {
      // Rule: LIN-07.
      // Arrange
      const scoring = LinesScoring();

      // Act
      final points = scoring.pointsFor(before, _after(cells: 3, lines: 1));

      // Assert: 3 cells + 1 line x 10 x 1 = 13.
      expect(points, 13);
    });

    test('should_multiply_the_bonus_by_the_line_count_when_lines_combo', () {
      // Rule: LIN-07.
      // Arrange
      const scoring = LinesScoring();

      // Act
      final points = scoring.pointsFor(before, _after(cells: 3, lines: 3));

      // Assert: 3 cells + 3 lines x 10 x 3 = 93.
      expect(points, 93);
    });

    test('should_use_the_given_points_when_they_differ_from_default', () {
      // Rule: LIN-06, LIN-07.
      // Arrange
      const scoring = LinesScoring(pointsPerCell: 2, pointsPerLine: 5);

      // Act
      final points = scoring.pointsFor(before, _after(cells: 3, lines: 2));

      // Assert: 3 x 2 + 2 x 5 x 2 = 26.
      expect(points, 26);
    });

    test('should_apply_the_streak_when_it_reaches_the_threshold', () {
      // Rule: LIN-08.
      // Arrange: the first clearing turn has a streak of 1, the second of 2.
      final first = stateWith()..streak = 1;
      final second = stateWith()..streak = 2;

      // Act
      final applies = [
        LinesScoring.streakApplies(before, first),
        LinesScoring.streakApplies(first, second),
      ];

      // Assert
      expect(applies, [false, true]);
    });
  });
}
