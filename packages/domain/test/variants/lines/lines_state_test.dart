import 'package:domain/variants/lines/lines_turn.dart';
import 'package:test/test.dart';

import 'lines_helpers.dart';

void main() {
  group('LinesState', () {
    test('should_record_the_cells_placed_when_a_piece_is_placed', () {
      // Rule: LIN-06.
      // Arrange
      final state = stateWith();

      // Act
      state.placed(3);

      // Assert
      expect(state.lastTurn.cellsPlaced, 3);
    });

    test('should_raise_the_streak_when_a_turn_clears_lines', () {
      // Rule: LIN-08.
      // Arrange
      final state = stateWith()..placed(1);

      // Act
      state
        ..cleared(1)
        ..cleared(2);

      // Assert
      expect(state.streak, 2);
    });

    test('should_keep_the_cells_placed_when_the_turn_clears_lines', () {
      // Rule: LIN-07.
      // Arrange
      final state = stateWith()..placed(4);

      // Act
      state.cleared(2);

      // Assert
      expect(state.lastTurn.cellsPlaced, 4);
    });

    test('should_record_the_lines_cleared_when_the_turn_clears_lines', () {
      // Rule: LIN-07.
      // Arrange
      final state = stateWith()..placed(4);

      // Act
      state.cleared(2);

      // Assert
      expect(state.lastTurn.linesCleared, 2);
    });

    test('should_reset_the_streak_when_a_turn_clears_nothing', () {
      // Rule: LIN-08.
      // Arrange
      final state = stateWith()
        ..cleared(1)
        ..cleared(1);

      // Act
      state.clearedNothing();

      // Assert
      expect(state.streak, 0);
    });

    test('should_record_no_lines_cleared_when_a_turn_clears_nothing', () {
      // Rule: LIN-07.
      // Arrange: a state whose last turn cleared two lines.
      final state = stateWith(
        lastTurn: const LinesTurn(cellsPlaced: 4, linesCleared: 2),
      );

      // Act
      state.clearedNothing();

      // Assert
      expect(state.lastTurn.linesCleared, 0);
    });

    test('should_add_the_points_to_the_score_when_points_are_added', () {
      // Rule: LIN-06.
      // Arrange
      final state = stateWith()..addPoints(10);

      // Act
      state.addPoints(32);

      // Assert
      expect(state.score, 42);
    });

    test('should_refuse_the_points_when_they_are_negative', () {
      // Rule: LIN-06.
      // Arrange
      final state = stateWith();

      // Act
      void add() => state.addPoints(-1);

      // Assert
      expect(add, throwsArgumentError);
    });
  });

  group('LinesTurn', () {
    test('should_keep_the_cells_placed_when_lines_cleared_are_added', () {
      // Rule: LIN-07.
      // Arrange
      const turn = LinesTurn(cellsPlaced: 5);

      // Act
      final cleared = turn.withLinesCleared(3);

      // Assert
      expect(cleared.cellsPlaced, 5);
    });
  });
}
