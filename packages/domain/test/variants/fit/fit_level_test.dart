import 'package:domain/shared/level_id.dart';
import 'package:domain/variants/fit/fit_level.dart';
import 'package:test/test.dart';

import 'fit_test_support.dart';

void main() {
  group('FitLevel', () {
    test('should_lose_no_star_when_moves_are_exactly_the_minimum', () {
      // Rule: FIT-13.
      // Arrange
      final level = smallLevel();

      // Act
      final lost = [level.starsLostToMoves(4), level.starsLostToMoves(6)];

      // Assert: minimum 4 loses nothing; exactly the second limit, 6, loses
      // only one.
      expect(lost, [0, 1]);
    });

    test('should_lose_no_star_when_the_time_is_exactly_the_first_limit', () {
      // Rule: FIT-13.
      // Arrange
      final level = smallLevel();

      // Act
      final lost = [
        level.starsLostToTime(const Duration(seconds: 30)),
        level.starsLostToTime(const Duration(seconds: 45)),
        level.starsLostToTime(const Duration(seconds: 60)),
        level.starsLostToTime(const Duration(seconds: 61)),
      ];

      // Assert
      expect(lost, [0, 1, 1, 2]);
    });

    test('should_refuse_a_minimum_when_it_is_below_the_number_of_pieces', () {
      // Rule: FIT-02.
      // Act: four pieces need at least four placements.
      FitLevel create() => FitLevel(
        id: LevelId('bad'),
        layout: smallFigure,
        pieces: [line(0, 3), line(1, 2), line(2, 1), line(3, 1)],
        minimumMoves: 3,
        secondMoveLimit: 5,
        firstTimeLimit: Duration.zero,
        secondTimeLimit: Duration.zero,
      );

      // Assert
      expect(create, throwsArgumentError);
    });

    test('should_refuse_a_second_time_limit_when_it_is_below_the_first', () {
      // Rule: FIT-01.
      // Act
      FitLevel create() => FitLevel(
        id: LevelId('bad'),
        layout: smallFigure,
        pieces: [line(0, 1)],
        minimumMoves: 1,
        secondMoveLimit: 1,
        firstTimeLimit: const Duration(seconds: 2),
        secondTimeLimit: const Duration(seconds: 1),
      );

      // Assert
      expect(create, throwsArgumentError);
    });

    test('should_refuse_a_second_move_limit_when_it_is_below_the_minimum', () {
      // Rule: FIT-01.
      // Act
      FitLevel create() => FitLevel(
        id: LevelId('bad'),
        layout: smallFigure,
        pieces: [line(0, 1)],
        minimumMoves: 4,
        secondMoveLimit: 3,
        firstTimeLimit: Duration.zero,
        secondTimeLimit: Duration.zero,
      );

      // Assert
      expect(create, throwsArgumentError);
    });
  });
}
