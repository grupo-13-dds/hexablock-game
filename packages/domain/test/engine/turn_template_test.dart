import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/engine/turn_template.dart';
import 'package:domain/engine/validation.dart';
import 'package:domain/engine/outcome.dart';
import 'package:test/test.dart';

import 'fake_game.dart';

void main() {
  group('TurnTemplate', () {
    test('should_run_steps_in_fixed_order_when_a_move_is_accepted', () {
      // Arrange
      final log = <String>[];
      final rules = FakeRules(log);

      // Act
      rules.takeTurn(FakeState(), 3);

      // Assert
      expect(log, ['validate', 'apply', 'resolve', 'score']);
    });

    test('should_leave_original_state_untouched_when_a_move_is_accepted', () {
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

    test(
      'should_return_the_points_without_adding_them_when_move_is_accepted',
      () {
        // Arrange
        final state = FakeState(score: 10);

        // Act
        final result = FakeRules().takeTurn(state, 3);

        // Assert
        expect(result.points, 3);
        expect(result.state.score, 10);
        expect(result.accepted, isTrue);
        expect(result.events.map((e) => e.name), ['FakeEvent']);
      },
    );

    test('should_return_original_state_and_rejection_when_move_is_invalid', () {
      // Arrange
      final state = FakeState(counter: 2);

      // Act
      final result = FakeRules().takeTurn(state, 0);

      // Assert
      expect(result.accepted, isFalse);
      expect(result.state, same(state));
      expect(result.points, 0);
      expect(result.rejection, 'zero is not a move');
      // The rejection travels only in `rejection`; the engine announces it.
      expect(result.events, isEmpty);
    });

    test('should_skip_apply_when_move_is_invalid', () {
      // Arrange
      final log = <String>[];

      // Act
      FakeRules(log).takeTurn(FakeState(), 0);

      // Assert
      expect(log, isNot(contains('apply')));
    });

    test('should_report_won_when_the_counter_reaches_ten', () {
      // Arrange
      final state = FakeState(counter: 8);

      // Act
      final rules = FakeRules();
      final result = rules.takeTurn(state, 2);

      // Assert
      expect(rules.evaluate(result.state), Outcome.won);
    });

    test('should_report_lost_when_the_counter_falls_to_minus_five', () {
      // Arrange
      final state = FakeState(counter: -3);

      // Act
      final rules = FakeRules();
      final result = rules.takeTurn(state, -2);

      // Assert
      expect(rules.evaluate(result.state), Outcome.lost);
    });

    test('should_score_zero_when_a_subclass_does_not_override_score', () {
      // Arrange
      final rules = _FakeBareRules();

      // Act
      final result = rules.takeTurn(FakeState(), 1);

      // Assert
      expect(result.points, 0);
    });
  });
}

/// Implements only the abstract steps, so the default hooks are used.
final class _FakeBareRules extends TurnTemplate<FakeCell, int, FakeState> {
  @override
  Validation validate(FakeState state, int move) => const Validation.accepted();

  @override
  void apply(FakeState state, int move, List<IDomainEvent> events) {
    state.counter += move;
  }

  @override
  Outcome evaluate(FakeState state) => Outcome.playing;
}
