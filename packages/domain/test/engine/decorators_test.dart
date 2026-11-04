import 'package:domain/engine/decorators/bonus_multiplier_decorator.dart';
import 'package:domain/engine/decorators/game_rules_decorator.dart';
import 'package:domain/engine/decorators/timed_rules_decorator.dart';
import 'package:domain/engine/events/move_rejected.dart';
import 'package:domain/engine/game_engine.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/engine/i_game_rules.dart';
import 'package:domain/engine/match_timer.dart';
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

  group('TimedRulesDecorator', () {
    test('should_accept_moves_when_time_is_below_the_limit', () {
      // Arrange
      final clock = FakeClock();
      final timer = MatchTimer(clock)..start();
      final rules = TimedRulesDecorator<FakeCell, int, FakeState>(
        FakeRules(),
        timer,
        const Duration(seconds: 10),
      );
      clock.time = const Duration(seconds: 9);

      // Act
      final result = rules.takeTurn(FakeState(), 1);

      // Assert
      expect(result.accepted, isTrue);
      expect(rules.evaluate(result.state), Outcome.playing);
    });

    test('should_reject_validate_when_time_reaches_the_limit', () {
      // Arrange
      final clock = FakeClock();
      final timer = MatchTimer(clock)..start();
      final rules = TimedRulesDecorator<FakeCell, int, FakeState>(
        FakeRules(),
        timer,
        const Duration(seconds: 10),
      );
      clock.time = const Duration(seconds: 10);

      // Act
      final validation = rules.validate(FakeState(), 1);

      // Assert
      expect(validation.isAccepted, isFalse);
      expect(validation.reason, 'time is up');
    });

    test('should_reject_the_turn_with_original_state_when_time_is_up', () {
      // Arrange
      final clock = FakeClock();
      final timer = MatchTimer(clock)..start();
      final rules = TimedRulesDecorator<FakeCell, int, FakeState>(
        FakeRules(),
        timer,
        const Duration(seconds: 10),
      );
      final state = FakeState();
      clock.time = const Duration(seconds: 11);

      // Act
      final result = rules.takeTurn(state, 1);

      // Assert
      expect(result.accepted, isFalse);
      expect(result.state, same(state));
      expect(result.events.single, isA<MoveRejected>());
      expect(result.outcome, Outcome.lost);
    });

    test('should_evaluate_lost_when_time_reaches_the_limit', () {
      // Arrange
      final clock = FakeClock();
      final timer = MatchTimer(clock)..start();
      final rules = TimedRulesDecorator<FakeCell, int, FakeState>(
        FakeRules(),
        timer,
        const Duration(seconds: 10),
      );
      clock.time = const Duration(seconds: 10);

      // Act
      final outcome = rules.evaluate(FakeState());

      // Assert
      expect(outcome, Outcome.lost);
    });

    test(
      'should_end_the_match_in_game_over_when_time_runs_out_in_the_engine',
      () {
        // Arrange
        final clock = FakeClock();
        final timer = MatchTimer(clock);
        final engine = GameEngine<FakeCell, int, FakeState>(
          TimedRulesDecorator<FakeCell, int, FakeState>(
            FakeRules(),
            timer,
            const Duration(seconds: 10),
          ),
          FakeState(),
          initial: const MenuState<int>(),
          timer: timer,
        )..start();
        clock.time = const Duration(seconds: 12);

        // Act
        final played = engine.play(1);

        // Assert
        expect(played, isFalse);
        expect(engine.matchState.name, 'game over');
      },
    );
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

    test('should_stack_over_a_timed_decorator_when_wrapped_twice', () {
      // Arrange
      final clock = FakeClock();
      final timer = MatchTimer(clock)..start();
      final rules = BonusMultiplierDecorator<FakeCell, int, FakeState>(
        TimedRulesDecorator<FakeCell, int, FakeState>(
          FakeRules(),
          timer,
          const Duration(seconds: 10),
        ),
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
