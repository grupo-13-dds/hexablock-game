import 'package:domain/engine/decorators/bonus_multiplier_scoring.dart';
import 'package:domain/engine/decorators/scoring_policy_decorator.dart';
import 'package:domain/engine/decorators/timed_scoring.dart';
import 'package:domain/engine/events/i_domain_event.dart';
import 'package:domain/shared/i_scoring_policy.dart';
import 'package:test/test.dart';

import 'fake_game.dart';

/// Earns a fixed number of points on every turn.
final class _FakeFixedScoring implements IScoringPolicy<FakeState> {
  const _FakeFixedScoring(this._points);

  final int _points;

  @override
  int pointsFor(FakeState before, FakeState after, List<IDomainEvent> events) =>
      _points;
}

/// Records the arguments it receives and earns the counter's change.
final class _FakeRecordingScoring implements IScoringPolicy<FakeState> {
  final List<(FakeState, FakeState, List<IDomainEvent>)> calls = [];

  @override
  int pointsFor(FakeState before, FakeState after, List<IDomainEvent> events) {
    calls.add((before, after, events));
    return after.counter - before.counter;
  }
}

/// Changes nothing, so it shows what the base decorator does on its own.
final class _FakePassThrough extends ScoringPolicyDecorator<FakeState> {
  _FakePassThrough(super.inner);
}

void main() {
  group('ScoringPolicyDecorator', () {
    test('should_forward_the_turn_to_the_inner_policy_when_not_overridden', () {
      // Rule: PAT-06.
      // Arrange
      final inner = _FakeRecordingScoring();
      final IScoringPolicy<FakeState> policy = _FakePassThrough(inner);
      final before = FakeState(counter: 1);
      final after = FakeState(counter: 4);
      final events = <IDomainEvent>[const FakeEvent(3)];

      // Act
      final points = policy.pointsFor(before, after, events);

      // Assert
      expect(points, 3);
      expect(inner.calls.single.$1, same(before));
      expect(inner.calls.single.$2, same(after));
      expect(inner.calls.single.$3, same(events));
    });
  });

  group('BonusMultiplierScoring', () {
    test('should_multiply_the_inner_points_when_the_condition_holds', () {
      // Rule: PAT-06, LIN-08.
      // Arrange
      final policy = BonusMultiplierScoring<FakeState>(
        const _FakeFixedScoring(4),
        factor: 3,
        when: (before, after, events) => after.counter >= 2,
      );

      // Act
      final points = policy.pointsFor(
        FakeState(),
        FakeState(counter: 2),
        const [],
      );

      // Assert
      expect(points, 12);
    });

    test('should_keep_the_inner_points_when_the_condition_does_not_hold', () {
      // Rule: PAT-06, LIN-08.
      // Arrange
      final policy = BonusMultiplierScoring<FakeState>(
        const _FakeFixedScoring(4),
        factor: 3,
        when: (before, after, events) => after.counter >= 5,
      );

      // Act
      final points = policy.pointsFor(
        FakeState(),
        FakeState(counter: 2),
        const [],
      );

      // Assert
      expect(points, 4);
    });

    test('should_pass_the_turn_to_the_condition_when_deciding', () {
      // Rule: PAT-06.
      // Arrange
      final seen = <(FakeState, FakeState, List<IDomainEvent>)>[];
      final policy = BonusMultiplierScoring<FakeState>(
        const _FakeFixedScoring(1),
        factor: 2,
        when: (before, after, events) {
          seen.add((before, after, events));
          return true;
        },
      );
      final before = FakeState();
      final after = FakeState(counter: 1);
      final events = <IDomainEvent>[const FakeEvent(1)];

      // Act
      policy.pointsFor(before, after, events);

      // Assert
      expect(seen.single.$1, same(before));
      expect(seen.single.$2, same(after));
      expect(seen.single.$3, same(events));
    });

    test('should_throw_when_the_factor_is_below_one', () {
      // Rule: PAT-06.
      // Arrange
      BonusMultiplierScoring<FakeState> create() =>
          BonusMultiplierScoring<FakeState>(
            const _FakeFixedScoring(1),
            factor: 0,
            when: (before, after, events) => true,
          );

      // Act / Assert
      expect(create, throwsArgumentError);
    });

    test('should_stack_over_another_decorator_when_wrapped_twice', () {
      // Rule: PAT-06.
      // Arrange
      final policy = BonusMultiplierScoring<FakeState>(
        _FakePassThrough(const _FakeFixedScoring(4)),
        factor: 2,
        when: (before, after, events) => true,
      );

      // Act
      final points = policy.pointsFor(FakeState(), FakeState(), const []);

      // Assert
      expect(points, 8);
    });
  });

  group('TimedScoring', () {
    test(
      'should_adjust_the_inner_points_with_the_elapsed_time_when_scoring',
      () {
        // Rule: PAT-06, FIT-13.
        // Arrange
        final seen = <(int, Duration)>[];
        final policy = TimedScoring<FakeState>(
          const _FakeFixedScoring(3),
          FakeTimed(const Duration(seconds: 40)),
          adjust: (points, elapsed) {
            seen.add((points, elapsed));
            return points - 1;
          },
        );

        // Act
        final points = policy.pointsFor(FakeState(), FakeState(), const []);

        // Assert
        expect(points, 2);
        expect(seen, [(3, const Duration(seconds: 40))]);
      },
    );

    test('should_read_the_time_when_scoring_not_when_created', () {
      // Rule: FIT-11, FIT-13.
      // Arrange
      final time = FakeTimed();
      Duration? seen;
      final policy = TimedScoring<FakeState>(
        const _FakeFixedScoring(3),
        time,
        adjust: (points, elapsed) {
          seen = elapsed;
          return points;
        },
      );
      time.elapsed = const Duration(minutes: 2);

      // Act
      policy.pointsFor(FakeState(), FakeState(), const []);

      // Assert
      expect(seen, const Duration(minutes: 2));
    });
  });
}
