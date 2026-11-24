import 'package:application/use_cases/apply_move_request.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/pause_game_use_case.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/lines/color.dart';
import 'package:domain/variants/lines/lines_factory.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';
import 'package:test/test.dart';

/// A clock that never moves, so a test's match has no playing time.
final class _FakeClock implements IClock {
  @override
  Duration now() => Duration.zero;
}

void main() {
  const pauseGame = PauseGameUseCase();

  group('PauseGameUseCase', () {
    test(
      'should_pause_the_match_when_it_is_playing_even_without_undo',
      () async {
        // Rule: PAT-12, LIN-10.
        // Arrange: Lines' session has no undo, and pauses all the same.
        final session = await StartGameUseCase(
          const LinesFactory(HexGeometry()),
          _FakeClock(),
        ).execute(const StartGameRequest(seed: 3));

        // Act
        final result = await pauseGame.execute(session);

        // Assert
        expect(result.accepted, isTrue);
        expect(session.phase, MatchPhase.paused);
      },
    );

    test('should_refuse_moves_when_the_match_is_paused', () async {
      // Rule: PAT-12.
      // Arrange
      final session = await StartGameUseCase(
        const LinesFactory(HexGeometry()),
        _FakeClock(),
      ).execute(const StartGameRequest(seed: 3));
      await pauseGame.execute(session);

      // Act
      final result = await ApplyMoveUseCase<Color, PlacePiece, LinesState>()
          .execute(
            ApplyMoveRequest(session, const PlacePiece(0, HexCoord(0, 0))),
          );

      // Assert: nothing was played.
      expect(result.accepted, isFalse);
      expect(result.reason, 'paused: play not allowed');
      expect(session.moves, 0);
    });

    test('should_refuse_the_pause_when_the_match_is_already_paused', () async {
      // Rule: PAT-12.
      // Arrange
      final session = await StartGameUseCase(
        const LinesFactory(HexGeometry()),
        _FakeClock(),
      ).execute(const StartGameRequest(seed: 3));
      await pauseGame.execute(session);

      // Act
      final result = await pauseGame.execute(session);

      // Assert
      expect(result.accepted, isFalse);
      expect(result.reason, 'paused: pause not allowed');
      expect(session.phase, MatchPhase.paused);
    });
  });
}
