import 'package:domain/engine/level_id.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/fit/fit_level.dart';
import 'package:domain/variants/fit/star_brackets.dart';
import 'package:test/test.dart';

import '../../support/drawn_figure.dart';

import 'fit_test_support.dart';

void main() {
  group('FitLevel', () {
    test('should_refuse_a_minimum_when_it_is_below_the_number_of_pieces', () {
      // Rule: FIT-02.
      // Act: four pieces need at least four placements.
      FitLevel create() => FitLevel(
        id: LevelId('bad'),
        figure: drawnCells(const HexGeometry(), smallFigure),
        pieces: [line(0, 3), line(1, 2), line(2, 1), line(3, 1)],
        brackets: StarBrackets(
          minimumMoves: 3,
          secondMoveLimit: 5,
          firstTimeLimit: Duration.zero,
          secondTimeLimit: Duration.zero,
        ),
      );

      // Assert
      expect(create, throwsArgumentError);
    });

    test('should_refuse_a_second_time_limit_when_it_is_below_the_first', () {
      // Rule: FIT-01.
      // Act
      FitLevel create() => FitLevel(
        id: LevelId('bad'),
        figure: drawnCells(const HexGeometry(), smallFigure),
        pieces: [line(0, 1)],
        brackets: StarBrackets(
          minimumMoves: 1,
          secondMoveLimit: 1,
          firstTimeLimit: const Duration(seconds: 2),
          secondTimeLimit: const Duration(seconds: 1),
        ),
      );

      // Assert
      expect(create, throwsArgumentError);
    });

    test('should_refuse_a_second_move_limit_when_it_is_below_the_minimum', () {
      // Rule: FIT-01.
      // Act
      FitLevel create() => FitLevel(
        id: LevelId('bad'),
        figure: drawnCells(const HexGeometry(), smallFigure),
        pieces: [line(0, 1)],
        brackets: StarBrackets(
          minimumMoves: 4,
          secondMoveLimit: 3,
          firstTimeLimit: Duration.zero,
          secondTimeLimit: Duration.zero,
        ),
      );

      // Assert
      expect(create, throwsArgumentError);
    });
  });
}
