import 'package:application/use_cases/session_observers.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/variants/fit/events/i_fit_event.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/current_match_request.dart';
import 'package:application/use_cases/pause_game_use_case.dart';
import 'package:application/use_cases/resume_game_use_case.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/fit/fit_factory.dart';
import 'package:domain/variants/fit/fit_placement.dart';
import 'package:domain/variants/fit/fit_state.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:test/test.dart';

import '../support/fake_active_match.dart';
import 'fit_test_level.dart';

/// A clock the test moves forward by hand.
final class _FakeClock implements IClock {
  Duration time = Duration.zero;

  @override
  Duration now() => time;
}

/// The slot of a started Fit match of [testLevel], timed by [clock].
Future<
  FakeActiveMatch<
    UndoableGameSession<PieceId, FitPlacement, FitState, IFitEvent>
  >
>
_startFit(IClock clock) async {
  final match =
      FakeActiveMatch<
        UndoableGameSession<PieceId, FitPlacement, FitState, IFitEvent>
      >();
  await StartGameUseCase(
    FitFactory(testLevel(), const HexGeometry()),
    clock,
    match,
    SessionObservers(
      turns: const <IObserver<IFitEvent>>[],
      match: const [],
      failures: const [],
    ),
  ).execute(const StartGameRequest(seed: 1));
  return match;
}

void main() {
  group('ResumeGameUseCase', () {
    test(
      'should_resume_the_match_without_its_paused_time_when_it_is_paused',
      () async {
        // Rule: FIT-11.
        // Arrange: 10 s played, 20 s paused, then 5 s played.
        final clock = _FakeClock();
        final match = await _startFit(clock);
        clock.time = const Duration(seconds: 10);
        await PauseGameUseCase(match).execute(const CurrentMatchRequest());
        clock.time = const Duration(seconds: 30);

        // Act
        final result = await ResumeGameUseCase(
          match,
        ).execute(const CurrentMatchRequest());
        clock.time = const Duration(seconds: 35);

        // Assert: playing again, and the paused 20 s are not counted.
        expect(result.accepted, isTrue);
        expect(match.current.phase, MatchPhase.playing);
        expect(match.current.elapsed, const Duration(seconds: 15));
      },
    );

    test('should_accept_moves_again_when_the_match_is_resumed', () async {
      // Rule: PAT-12.
      // Arrange
      final match = await _startFit(_FakeClock());
      await PauseGameUseCase(match).execute(const CurrentMatchRequest());
      await ResumeGameUseCase(match).execute(const CurrentMatchRequest());

      // Act
      final result =
          await ApplyMoveUseCase<PieceId, FitPlacement, FitState, IFitEvent>(
            match,
          ).execute(testSolution.first);

      // Assert
      expect(result.accepted, isTrue);
      expect(match.current.moves, 1);
    });

    test('should_refuse_the_resume_when_the_match_is_playing', () async {
      // Rule: PAT-12.
      // Arrange
      final match = await _startFit(_FakeClock());

      // Act
      final result = await ResumeGameUseCase(
        match,
      ).execute(const CurrentMatchRequest());

      // Assert
      expect(result.accepted, isFalse);
      expect(result.reason, 'playing: resume not allowed');
      expect(match.current.phase, MatchPhase.playing);
    });
  });
}
