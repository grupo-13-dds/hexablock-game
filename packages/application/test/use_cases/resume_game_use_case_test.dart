import 'package:application/use_cases/apply_move_request.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/pause_game_use_case.dart';
import 'package:application/use_cases/resume_game_use_case.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/fit/fit_factory.dart';
import 'package:domain/variants/fit/fit_placement.dart';
import 'package:domain/variants/fit/fit_state.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:test/test.dart';

import 'fit_test_level.dart';

/// A clock the test moves forward by hand.
final class _FakeClock implements IClock {
  Duration time = Duration.zero;

  @override
  Duration now() => time;
}

void main() {
  const pauseGame = PauseGameUseCase();
  const resumeGame = ResumeGameUseCase();

  group('ResumeGameUseCase', () {
    test(
      'should_resume_the_match_without_its_paused_time_when_it_is_paused',
      () async {
        // Rule: FIT-11.
        // Arrange: 10 s played, 20 s paused, then 5 s played.
        final clock = _FakeClock();
        final session = await StartGameUseCase(
          FitFactory(testLevel(), const HexGeometry()),
          clock,
        ).execute(const StartGameRequest(seed: 1));
        clock.time = const Duration(seconds: 10);
        await pauseGame.execute(session);
        clock.time = const Duration(seconds: 30);

        // Act
        final result = await resumeGame.execute(session);
        clock.time = const Duration(seconds: 35);

        // Assert: playing again, and the paused 20 s are not counted.
        expect(result.accepted, isTrue);
        expect(session.phase, MatchPhase.playing);
        expect(session.elapsed, const Duration(seconds: 15));
      },
    );

    test('should_accept_moves_again_when_the_match_is_resumed', () async {
      // Rule: PAT-12.
      // Arrange
      final session = await StartGameUseCase(
        FitFactory(testLevel(), const HexGeometry()),
        _FakeClock(),
      ).execute(const StartGameRequest(seed: 1));
      await pauseGame.execute(session);
      await resumeGame.execute(session);

      // Act
      final result = await ApplyMoveUseCase<PieceId, FitPlacement, FitState>()
          .execute(ApplyMoveRequest(session, testSolution.first));

      // Assert
      expect(result.accepted, isTrue);
      expect(session.moves, 1);
    });

    test('should_refuse_the_resume_when_the_match_is_playing', () async {
      // Rule: PAT-12.
      // Arrange
      final session = await StartGameUseCase(
        FitFactory(testLevel(), const HexGeometry()),
        _FakeClock(),
      ).execute(const StartGameRequest(seed: 1));

      // Act
      final result = await resumeGame.execute(session);

      // Assert
      expect(result.accepted, isFalse);
      expect(result.reason, 'playing: resume not allowed');
      expect(session.phase, MatchPhase.playing);
    });
  });
}
