import 'package:application/use_cases/session_observers.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/variants/fit/events/i_fit_event.dart';
import 'package:application/aspects/logged_use_case.dart';
import 'package:application/i_use_case.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/fit/fit_factory.dart';
import 'package:domain/variants/fit/fit_placement.dart';
import 'package:domain/variants/fit/fit_state.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:test/test.dart';

import '../support/fake_active_match.dart';
import '../support/fake_logger.dart';
import '../use_cases/fit_test_level.dart';

/// A use case that doubles its input, or throws when told to.
final class _FakeDoubling implements IUseCase<int, int> {
  _FakeDoubling({this.fails = false});

  final bool fails;
  int calls = 0;

  @override
  Future<int> execute(int input) async {
    calls++;
    if (fails) throw StateError('broken');
    return input * 2;
  }
}

/// A clock that never moves, so a test's match has no playing time.
final class _FakeClock implements IClock {
  @override
  Duration now() => Duration.zero;
}

/// A clock that moves 5 ms forward each time it is read.
final class _FakeSteppingClock implements IClock {
  Duration _now = Duration.zero;

  @override
  Duration now() => _now += const Duration(milliseconds: 5);
}

void main() {
  group('LoggedUseCase', () {
    test(
      'should_return_the_inner_output_and_log_start_and_end_when_it_succeeds',
      () async {
        // Rule: AOP-01.
        // Arrange
        final inner = _FakeDoubling();
        final logger = FakeLogger();
        final logged = LoggedUseCase(
          inner,
          logger,
          _FakeSteppingClock(),
          name: 'Double',
        );

        // Act
        final output = await logged.execute(21);

        // Assert: the same output, one call, and the two log lines, the
        // second with the time taken and the result.
        expect(output, 42);
        expect(inner.calls, 1);
        expect(logger.messages, [
          'Double started',
          'Double finished in 5 ms: 42',
        ]);
      },
    );

    test(
      'should_rethrow_and_log_the_failure_when_the_inner_use_case_throws',
      () async {
        // Rule: AOP-01.
        // Arrange
        final logger = FakeLogger();
        final logged = LoggedUseCase(
          _FakeDoubling(fails: true),
          logger,
          _FakeSteppingClock(),
          name: 'Double',
        );

        // Act
        Future<int> run() => logged.execute(21);

        // Assert: the error still reaches the caller, and its type is logged,
        // never its text.
        await expectLater(run, throwsStateError);
        expect(logger.messages, [
          'Double started',
          'Double failed in 5 ms: StateError',
        ]);
      },
    );

    test('should_log_a_move_when_it_wraps_apply_move', () async {
      // Rule: AOP-01.
      // Arrange: the generic move use case, wrapped as main will wrap it.
      final match =
          FakeActiveMatch<
            UndoableGameSession<PieceId, FitPlacement, FitState, IFitEvent>
          >();
      await StartGameUseCase(
        FitFactory(testLevel(), const HexGeometry()),
        _FakeClock(),
        match,
        SessionObservers(
          turns: const <IObserver<IFitEvent>>[],
          match: const [],
          failures: const [],
        ),
      ).execute(const StartGameRequest(seed: 1));
      final logger = FakeLogger();
      final applyMove = LoggedUseCase(
        ApplyMoveUseCase<PieceId, FitPlacement, FitState, IFitEvent>(match),
        logger,
        _FakeClock(),
        name: 'ApplyMove',
      );

      // Act
      final result = await applyMove.execute(testSolution.first);

      // Assert: the move was played, and the aspect logged it.
      expect(result.accepted, isTrue);
      expect(match.current.moves, 1);
      expect(logger.messages, [
        'ApplyMove started',
        'ApplyMove finished in 0 ms: accepted',
      ]);
    });
  });
}
