import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/engine/seeded_random.dart';
import 'package:domain/variants/fit/fit_factory.dart';
import 'package:domain/variants/fit/fit_rules.dart';
import 'package:domain/variants/fit/fit_scoring.dart';
import 'package:domain/variants/fit/fit_state.dart';
import 'package:test/test.dart';

import '../../support/match_support.dart';

import '../../engine/fake_game.dart';
import 'fit_test_support.dart';

/// The states before and after the winning placement of [smallLevel].
(FitState, FitState) _winningTurn() {
  final rules = FitRules(
    FitScoring(smallLevel().brackets, FakeMoveCounter()),
    smallLevel().id,
  );
  var state = initialStateOf(
    FitFactory(smallLevel(), const HexGeometry()),
    SeededRandom(1),
  );
  for (final move in solution.sublist(0, 3)) {
    state = rules.takeTurn(state, move).state;
  }
  return (state, rules.takeTurn(state, solution.last).state);
}

/// The stars for a level won in [moves] moves, the winning one included.
/// The counter holds only the moves committed before it: scoring runs before
/// the engine commits the winning move.
int _starsFor(int moves) {
  final (before, after) = _winningTurn();
  return FitScoring(
    smallLevel().brackets,
    FakeMoveCounter(moves - 1),
  ).pointsFor(before, after);
}

void main() {
  group('FitScoring', () {
    test('should_score_nothing_when_the_level_is_not_complete', () {
      // Rule: FIT-14.
      // Arrange
      final (before, _) = _winningTurn();
      final scoring = FitScoring(smallLevel().brackets, FakeMoveCounter(3));

      // Act
      final points = scoring.pointsFor(before, before);

      // Assert
      expect(points, 0);
    });

    test('should_give_three_stars_when_solved_in_the_minimum_moves', () {
      // Rule: FIT-12, FIT-14.
      // Act
      final stars = _starsFor(4);

      // Assert
      expect(stars, 3);
    });

    test('should_lose_one_star_when_moves_go_over_the_minimum', () {
      // Rule: FIT-13.
      // Act
      final stars = [_starsFor(5), _starsFor(6)];

      // Assert
      expect(stars, [2, 2]);
    });

    test('should_lose_no_star_when_the_time_is_exactly_the_first_limit', () {
      // Rule: FIT-13.
      // Arrange: three stars won; the limits are 30 s and 60 s.
      final scoring = FitScoring(smallLevel().brackets, FakeMoveCounter());

      // Act
      final stars = [
        scoring.starsAfterTime(3, const Duration(seconds: 30)),
        scoring.starsAfterTime(3, const Duration(seconds: 45)),
        scoring.starsAfterTime(3, const Duration(seconds: 60)),
        scoring.starsAfterTime(3, const Duration(seconds: 61)),
      ];

      // Assert
      expect(stars, [3, 2, 2, 1]);
    });

    test('should_keep_one_star_when_moves_and_time_take_more', () {
      // Rule: FIT-12.
      // Arrange: one star left after the moves; time takes two more.
      final scoring = FitScoring(smallLevel().brackets, FakeMoveCounter());

      // Act
      final stars = scoring.starsAfterTime(1, const Duration(minutes: 5));

      // Assert
      expect(stars, 1);
    });

    test('should_keep_zero_when_the_turn_won_nothing', () {
      // Rule: FIT-14.
      // Arrange
      final scoring = FitScoring(smallLevel().brackets, FakeMoveCounter());

      // Act
      final stars = scoring.starsAfterTime(0, const Duration(minutes: 5));

      // Assert
      expect(stars, 0);
    });

    test('should_lose_two_stars_when_moves_go_over_the_second_limit', () {
      // Rule: FIT-13.
      // Act
      final stars = _starsFor(7);

      // Assert
      expect(stars, 1);
    });
  });
}
