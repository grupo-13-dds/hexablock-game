import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:domain/capabilities/i_undoable.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/game_session.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/fit/fit_factory.dart';
import 'package:domain/variants/lines/lines_factory.dart';
import 'package:test/test.dart';

import 'fit_test_level.dart';

/// A clock that never moves, so a test's match has no playing time.
final class _FakeClock implements IClock {
  @override
  Duration now() => Duration.zero;
}

void main() {
  group('StartGameUseCase', () {
    test(
      'should_return_a_started_session_without_undo_when_lines_starts',
      () async {
        // Rule: ARC-03, LIN-10.
        // Arrange
        final startGame = StartGameUseCase(
          const LinesFactory(HexGeometry()),
          _FakeClock(),
        );

        // Act
        final session = await startGame.execute(
          const StartGameRequest(seed: 7),
        );

        // Assert: ready to play, no move made, and no undo to ask for.
        expect(session, isA<GameSession<Object?, Object, Object?>>());
        expect(session, isNot(isA<IUndoable>()));
        expect(session.phase, MatchPhase.playing);
        expect(session.moves, 0);
      },
    );

    test('should_return_a_started_session_with_undo_when_fit_starts', () async {
      // Rule: ARC-03, FIT-09.
      // Arrange
      final startGame = StartGameUseCase(
        FitFactory(testLevel(), const HexGeometry()),
        _FakeClock(),
      );

      // Act
      final session = await startGame.execute(const StartGameRequest(seed: 1));

      // Assert
      expect(session, isA<UndoableGameSession<Object?, Object, Object?>>());
      expect(session.phase, MatchPhase.playing);
      expect(session.canUndo, isFalse);
    });

    test('should_deal_the_same_game_when_the_seed_is_the_same', () async {
      // Rule: LIN-11.
      // Arrange
      final startGame = StartGameUseCase(
        const LinesFactory(HexGeometry()),
        _FakeClock(),
      );

      // Act
      final first = await startGame.execute(const StartGameRequest(seed: 99));
      final second = await startGame.execute(const StartGameRequest(seed: 99));

      // Assert: the same first tray, from two separate matches.
      expect(
        second.copyState().tray.pieces.map((piece) => '$piece'),
        first.copyState().tray.pieces.map((piece) => '$piece'),
      );
      expect(identical(first, second), isFalse);
    });
  });
}
