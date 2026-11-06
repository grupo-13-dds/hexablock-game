import 'package:domain/capabilities/i_move_counted.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/variants/fit/fit_factory.dart';
import 'package:domain/variants/fit/fit_rules.dart';
import 'package:domain/variants/fit/fit_scoring.dart';
import 'package:domain/variants/fit/fit_state.dart';
import 'package:test/test.dart';

import '../../engine/fake_game.dart';
import 'fit_test_support.dart';

/// Stub of the move count, set by each test.
final class _FakeMoveCount implements IMoveCounted {
  _FakeMoveCount(this.moves);

  @override
  int moves;
}

/// The states before and after the winning placement of [smallLevel].
(FitState, FitState) _winningTurn() {
  final rules = FitRules(FitScoring(smallLevel(), _FakeMoveCount(0)));
  var state = FitFactory(
    smallLevel(),
    MatchTimer(FakeClock()),
  ).createInitialState(1);
  for (final move in solution.sublist(0, 3)) {
    state = rules.takeTurn(state, move).state;
  }
  return (state, rules.takeTurn(state, solution.last).state);
}

int _starsFor(int moves) {
  final (before, after) = _winningTurn();
  return FitScoring(
    smallLevel(),
    _FakeMoveCount(moves),
  ).pointsFor(before, after, const []);
}

void main() {
  group('FitScoring', () {
    test('should_score_nothing_when_the_level_is_not_complete', () {
      // Rule: FIT-14.
      // Arrange
      final (before, _) = _winningTurn();
      final scoring = FitScoring(smallLevel(), _FakeMoveCount(3));

      // Act
      final points = scoring.pointsFor(before, before, const []);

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

    test('should_lose_two_stars_when_moves_go_over_the_second_limit', () {
      // Rule: FIT-13.
      // Act
      final stars = _starsFor(7);

      // Assert
      expect(stars, 1);
    });
  });
}
