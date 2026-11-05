import 'package:domain/engine/decorators/bonus_multiplier_decorator.dart';
import 'package:domain/engine/decorators/game_rules_decorator.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/engine/outcome.dart';
import 'package:test/test.dart';

import 'fake_game.dart';

final class _PassThrough extends GameRulesDecorator<FakeCell, int, FakeState> {
  _PassThrough(super.inner);
}

void main() {
  group('GameRulesDecorator', () {
    test('should_forward_all_three_calls_when_nothing_is_overridden', () {
      // Arrange
      final IGameRules<FakeCell, int, FakeState> rules = _PassThrough(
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
      expect(result.state.score, 6);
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
      expect(result.state.score, 2);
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
        _PassThrough(FakeRules()),
        factor: 2,
        when: (_) => true,
      );

      // Act
      final result = rules.takeTurn(FakeState(), 4);

      // Assert
      expect(result.points, 8);
    });
  });
}
