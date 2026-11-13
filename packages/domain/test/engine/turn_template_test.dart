import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/outcome.dart';
import 'package:domain/shared/i_scoring_policy.dart';
import 'package:test/test.dart';

import 'fake_game.dart';

void main() {
  group('TurnTemplate', () {
    test('should_run_steps_in_fixed_order_when_a_move_is_accepted', () {
      // Rule: PAT-13.
      // Arrange
      final log = <String>[];
      final rules = FakeRules(log);

      // Act
      rules.takeTurn(FakeState(), 3);

      // Assert
      expect(log, [
        'validate',
        'apply',
        'resolve',
        'score',
        'replenish',
        'evaluate',
      ]);
    });

    test('should_say_accepted_as_its_reason_when_a_move_is_accepted', () {
      // Rule: PAT-13.
      // Arrange
      final rules = FakeRules();

      // Act
      final result = rules.takeTurn(FakeState(), 3);

      // Assert: the reason is never null; an accepted turn says so.
      expect(result.accepted, isTrue);
      expect(result.reason, 'accepted');
    });

    test('should_leave_original_state_untouched_when_a_move_is_accepted', () {
      // Rule: PAT-04.
      // Arrange
      final state = FakeState(counter: 1);

      // Act
      final result = FakeRules().takeTurn(state, 3);

      // Assert
      expect(state.counter, 1);
      expect(state.board.cellCount, 0);
      expect(result.state.counter, 4);
      expect(result.state, isNot(same(state)));
    });

    test('should_add_the_points_to_the_score_once_when_move_is_accepted', () {
      // Rule: GEN-05.
      // Arrange
      final state = FakeState(score: 10);

      // Act
      final result = FakeRules().takeTurn(state, 3);

      // Assert
      expect(result.points, 3);
      expect(result.state.score, 13);
      expect(result.accepted, isTrue);
      expect(result.events.map((e) => e.name), ['FakeEvent']);
    });

    test('should_give_the_policy_the_state_before_and_after_when_scoring', () {
      // Rule: GEN-05.
      // Arrange
      final policy = _FakeRecordingScoring();
      final state = FakeState(counter: 2, score: 5);

      // Act
      FakeRules(null, policy).takeTurn(state, 3);

      // Assert
      expect(policy.seen, [(2, 5, 5, 1)]);
    });

    test('should_set_the_outcome_on_the_final_score_when_move_is_accepted', () {
      // Rule: GEN-03.
      // Arrange
      final state = FakeState(counter: 8);

      // Act
      final result = FakeRules().takeTurn(state, 2);

      // Assert
      expect(result.outcome, Outcome.won);
    });

    test(
      'should_set_the_outcome_to_lost_when_the_counter_falls_to_minus_5',
      () {
        // Rule: GEN-03.
        // Arrange
        final state = FakeState(counter: -3);

        // Act
        final result = FakeRules().takeTurn(state, -2);

        // Assert
        expect(result.outcome, Outcome.lost);
      },
    );

    test('should_return_original_state_and_rejection_when_move_is_invalid', () {
      // Rule: GEN-03.
      // Arrange
      final state = FakeState(counter: 2, score: 4);

      // Act
      final result = FakeRules().takeTurn(state, 0);

      // Assert
      expect(result.accepted, isFalse);
      expect(result.state, same(state));
      expect(result.state.score, 4);
      expect(result.points, 0);
      expect(result.reason, 'zero is not a move');
      // The rejection travels only in `reason`; the engine announces it.
      expect(result.events, isEmpty);
    });

    test('should_evaluate_the_unchanged_state_when_move_is_invalid', () {
      // Rule: GEN-03.
      // Arrange
      final state = FakeState(counter: 12);

      // Act
      final result = FakeRules().takeTurn(state, 0);

      // Assert
      expect(result.outcome, Outcome.won);
    });

    test('should_skip_apply_and_scoring_when_move_is_invalid', () {
      // Rule: PAT-13.
      // Arrange
      final log = <String>[];

      // Act
      FakeRules(log).takeTurn(FakeState(), 0);

      // Assert
      expect(log, ['validate', 'evaluate']);
    });
  });
}

/// Records what each call received: the counter before, the counter and the
/// score after (points not added yet), and the number of events. It earns no
/// points.
final class _FakeRecordingScoring implements IScoringPolicy<FakeState> {
  final List<(int, int, int, int)> seen = [];

  @override
  int pointsFor(FakeState before, FakeState after, List<IDomainEvent> events) {
    seen.add((before.counter, after.counter, after.score, events.length));
    return 0;
  }
}
