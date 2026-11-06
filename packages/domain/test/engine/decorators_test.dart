import 'package:domain/engine/decorators/bonus_multiplier_decorator.dart';
import 'package:domain/engine/decorators/game_rules_decorator.dart';
import 'package:domain/engine/decorators/timed_rules_decorator.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/engine/match_timer.dart';
import 'package:domain/engine/outcome.dart';
import 'package:test/test.dart';

import 'fake_game.dart';

final class _FakePassThrough
    extends GameRulesDecorator<FakeCell, int, FakeState> {
  _FakePassThrough(super.inner);
}

void main() {
  group('GameRulesDecorator', () {
    test('should_forward_all_three_calls_when_nothing_is_overridden', () {
      // Arrange
      final IGameRules<FakeCell, int, FakeState> rules = _FakePassThrough(
        FakeRules(),
      );
      final state = FakeState(counter: 9);

      // Act
      final result = rules.takeTurn(state, 1);

      // Assert
      expect(rules.validate(state, 0).isAccepted, isFalse);
      expect(result.state.counter, 10);
      expect(rules.evaluate(result.state), Outcome.won);
    });
  });

  group('BonusMultiplierDecorator', () {
    test('should_multiply_points_in_result_and_state_when_condition_holds', () {
      // Arrange
      final rules = BonusMultiplierDecorator<FakeCell, int, FakeState>(
        FakeRules(),
        factor: 3,
        when: (result) => result.points >= 2,
      );

      // Act
      final result = rules.takeTurn(FakeState(), 2);

      // Assert
      expect(result.points, 6);
      expect(result.state.score, 0);
    });

    test('should_keep_points_when_condition_does_not_hold', () {
      // Arrange
      final rules = BonusMultiplierDecorator<FakeCell, int, FakeState>(
        FakeRules(),
        factor: 3,
        when: (result) => result.points >= 5,
      );

      // Act
      final result = rules.takeTurn(FakeState(), 2);

      // Assert
      expect(result.points, 2);
      expect(result.state.score, 0);
    });

    test('should_leave_a_rejected_turn_alone_when_condition_would_hold', () {
      // Arrange
      final rules = BonusMultiplierDecorator<FakeCell, int, FakeState>(
        FakeRules(),
        factor: 3,
        when: (_) => true,
      );

      // Act
      final result = rules.takeTurn(FakeState(), 0);

      // Assert
      expect(result.accepted, isFalse);
      expect(result.points, 0);
    });

    test('should_reject_a_factor_below_one_when_created', () {
      // Arrange / Act / Assert
      expect(
        () => BonusMultiplierDecorator<FakeCell, int, FakeState>(
          FakeRules(),
          factor: 0,
          when: (_) => true,
        ),
        throwsArgumentError,
      );
    });

    test('should_stack_over_another_decorator_when_wrapped_twice', () {
      // Arrange
      final rules = BonusMultiplierDecorator<FakeCell, int, FakeState>(
        _FakePassThrough(FakeRules()),
        factor: 2,
        when: (_) => true,
      );

      // Act
      final result = rules.takeTurn(FakeState(), 4);

      // Assert
      expect(result.points, 8);
    });
  });

  group('TimedRulesDecorator', () {
    test('should_adjust_the_points_with_the_playing_time_when_accepted', () {
      // Rule: FIT-13.
      // Arrange
      final clock = FakeClock();
      final timer = MatchTimer(clock)..start();
      clock.time = const Duration(seconds: 40);
      Duration? seen;
      final rules = TimedRulesDecorator<FakeCell, int, FakeState>(
        FakeRules(),
        timer,
        adjust: (points, elapsed) {
          seen = elapsed;
          return points - 1;
        },
      );

      // Act
      final result = rules.takeTurn(FakeState(), 3);

      // Assert
      expect(seen, const Duration(seconds: 40));
      expect(result.points, 2);
      expect(result.state.counter, 3);
      expect(result.events.map((e) => e.name), ['FakeEvent']);
    });

    test('should_return_the_rejection_unchanged_when_the_move_is_invalid', () {
      // Rule: FIT-13.
      // Arrange
      var called = false;
      final rules = TimedRulesDecorator<FakeCell, int, FakeState>(
        FakeRules(),
        MatchTimer(FakeClock()),
        adjust: (points, elapsed) {
          called = true;
          return points;
        },
      );

      // Act
      final result = rules.takeTurn(FakeState(), 0);

      // Assert
      expect(result.accepted, isFalse);
      expect(result.rejection, 'zero is not a move');
      expect(called, isFalse);
    });
  });
}
