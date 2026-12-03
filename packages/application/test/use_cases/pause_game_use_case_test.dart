import 'package:application/use_cases/session_observers.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/current_match_request.dart';
import 'package:application/use_cases/pause_game_use_case.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/variants/lines/events/i_lines_event.dart';
import 'package:domain/engine/game_session.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/lines/piece_color.dart';
import 'package:domain/variants/lines/lines_factory.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';
import 'package:test/test.dart';

import '../support/fake_active_match.dart';

/// A clock that never moves, so a test's match has no playing time.
final class _FakeClock implements IClock {
  @override
  Duration now() => Duration.zero;
}

/// The slot of a started Lines match, a match without undo.
Future<
  FakeActiveMatch<GameSession<PieceColor, PlacePiece, LinesState, ILinesEvent>>
>
_startLines() async {
  final match =
      FakeActiveMatch<
        GameSession<PieceColor, PlacePiece, LinesState, ILinesEvent>
      >();
  await StartGameUseCase(
    const LinesFactory(HexGeometry()),
    _FakeClock(),
    match,
    SessionObservers(
      turns: const <IObserver<ILinesEvent>>[],
      match: const [],
      failures: const [],
    ),
  ).execute(const StartGameRequest(seed: 3));
  return match;
}

void main() {
  group('PauseGameUseCase', () {
    test(
      'should_pause_the_match_when_it_is_playing_even_without_undo',
      () async {
        // Rule: PAT-12, LIN-10.
        // Arrange: Lines' session has no undo, and pauses all the same.
        final match = await _startLines();

        // Act
        final result = await PauseGameUseCase(
          match,
        ).execute(const CurrentMatchRequest());

        // Assert
        expect(result.accepted, isTrue);
        expect(match.current.phase, MatchPhase.paused);
      },
    );

    test('should_refuse_moves_when_the_match_is_paused', () async {
      // Rule: PAT-12.
      // Arrange
      final match = await _startLines();
      await PauseGameUseCase(match).execute(const CurrentMatchRequest());

      // Act
      final result =
          await ApplyMoveUseCase<
                PieceColor,
                PlacePiece,
                LinesState,
                ILinesEvent
              >(match)
              .execute(const PlacePiece(0, HexCoord(0, 0)));

      // Assert: nothing was played.
      expect(result.accepted, isFalse);
      expect(result.reason, 'paused: play not allowed');
      expect(match.current.moves, 0);
    });

    test('should_refuse_the_pause_when_the_match_is_already_paused', () async {
      // Rule: PAT-12.
      // Arrange
      final match = await _startLines();
      final pauseGame = PauseGameUseCase(match);
      await pauseGame.execute(const CurrentMatchRequest());

      // Act
      final result = await pauseGame.execute(const CurrentMatchRequest());

      // Assert
      expect(result.accepted, isFalse);
      expect(result.reason, 'paused: pause not allowed');
      expect(match.current.phase, MatchPhase.paused);
    });
  });
}
