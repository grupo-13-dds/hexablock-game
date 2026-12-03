import 'package:application/use_cases/session_observers.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/variants/fit/events/i_fit_event.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:domain/capabilities/i_undoable.dart';
import 'package:domain/variants/lines/events/i_lines_event.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/game_session.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/fit/fit_factory.dart';
import 'package:domain/variants/fit/fit_placement.dart';
import 'package:domain/variants/fit/fit_state.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:domain/variants/lines/piece_color.dart';
import 'package:domain/variants/lines/lines_factory.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';
import 'package:domain/engine/events/i_match_event.dart';
import 'package:domain/engine/events/listener_failed.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:test/test.dart';

import '../support/fake_active_match.dart';
import '../support/fake_observer.dart';
import 'fit_test_level.dart';

/// A clock that never moves, so a test's match has no playing time.
final class _FakeClock implements IClock {
  @override
  Duration now() => Duration.zero;
}

void main() {
  group('StartGameUseCase', () {
    test(
      'should_tell_the_observers_from_the_start_when_a_match_starts',
      () async {
        // Rule: PAT-10.
        // Arrange
        final match =
            FakeActiveMatch<
              GameSession<PieceColor, PlacePiece, LinesState, ILinesEvent>
            >();
        final turns = FakeObserver<ILinesEvent>();
        final matchEvents = FakeObserver<IMatchEvent>();
        final startGame = StartGameUseCase(
          const LinesFactory(HexGeometry()),
          _FakeClock(),
          match,
          SessionObservers(
            turns: [turns],
            match: [matchEvents],
            failures: const [],
          ),
        );

        // Act
        await startGame.execute(const StartGameRequest(seed: 7));
        match.current.play(const PlacePiece(0, HexCoord.origin));

        // Assert: subscribed before the start, so the start was heard.
        expect(matchEvents.names, ['MatchStarted']);
        expect(turns.names.first, 'LinesPiecePlaced');
      },
    );

    test('should_tell_the_failure_observers_when_an_observer_throws', () async {
      // Rule: PAT-10.
      // Arrange
      final match =
          FakeActiveMatch<
            GameSession<PieceColor, PlacePiece, LinesState, ILinesEvent>
          >();
      final failing = FakeObserver<IMatchEvent>()
        ..onEachEvent = (_) => throw StateError('observer failed');
      final failures = FakeObserver<ListenerFailed>();
      final startGame = StartGameUseCase(
        const LinesFactory(HexGeometry()),
        _FakeClock(),
        match,
        SessionObservers(
          turns: const <IObserver<ILinesEvent>>[],
          match: [failing],
          failures: [failures],
        ),
      );

      // Act
      final result = await startGame.execute(const StartGameRequest(seed: 7));

      // Assert: the start went on, and the failure was told.
      expect(result.accepted, isTrue);
      expect(failures.names, ['ListenerFailed']);
    });

    test(
      'should_hold_the_started_match_and_accept_the_start_when_a_game_starts',
      () async {
        // Rule: ARC-03.
        // Arrange
        final match =
            FakeActiveMatch<
              GameSession<PieceColor, PlacePiece, LinesState, ILinesEvent>
            >();
        final startGame = StartGameUseCase(
          const LinesFactory(HexGeometry()),
          _FakeClock(),
          match,
          SessionObservers(
            turns: const <IObserver<ILinesEvent>>[],
            match: const [],
            failures: const [],
          ),
        );

        // Act
        final result = await startGame.execute(const StartGameRequest(seed: 7));

        // Assert: one match held, already playing, and the start accepted.
        expect(result.accepted, isTrue);
        expect(match.held, hasLength(1));
        expect(match.current.phase, MatchPhase.playing);
      },
    );

    test(
      'should_hold_a_started_session_without_undo_when_lines_starts',
      () async {
        // Rule: ARC-03, LIN-10.
        // Arrange
        final match =
            FakeActiveMatch<
              GameSession<PieceColor, PlacePiece, LinesState, ILinesEvent>
            >();
        final startGame = StartGameUseCase(
          const LinesFactory(HexGeometry()),
          _FakeClock(),
          match,
          SessionObservers(
            turns: const <IObserver<ILinesEvent>>[],
            match: const [],
            failures: const [],
          ),
        );

        // Act
        await startGame.execute(const StartGameRequest(seed: 7));

        // Assert: ready to play, no move made, and no undo to ask for.
        final session = match.current;
        expect(session, isNot(isA<IUndoable>()));
        expect(session.phase, MatchPhase.playing);
        expect(session.moves, 0);
      },
    );

    test('should_hold_a_started_session_with_undo_when_fit_starts', () async {
      // Rule: ARC-03, FIT-09.
      // Arrange
      final match =
          FakeActiveMatch<
            UndoableGameSession<PieceId, FitPlacement, FitState, IFitEvent>
          >();
      final startGame = StartGameUseCase(
        FitFactory(testLevel(), const HexGeometry()),
        _FakeClock(),
        match,
        SessionObservers(
          turns: const <IObserver<IFitEvent>>[],
          match: const [],
          failures: const [],
        ),
      );

      // Act
      await startGame.execute(const StartGameRequest(seed: 1));

      // Assert
      expect(match.current.phase, MatchPhase.playing);
      expect(match.current.canUndo, isFalse);
    });

    test('should_deal_the_same_game_when_the_seed_is_the_same', () async {
      // Rule: LIN-11.
      // Arrange
      final match =
          FakeActiveMatch<
            GameSession<PieceColor, PlacePiece, LinesState, ILinesEvent>
          >();
      final startGame = StartGameUseCase(
        const LinesFactory(HexGeometry()),
        _FakeClock(),
        match,
        SessionObservers(
          turns: const <IObserver<ILinesEvent>>[],
          match: const [],
          failures: const [],
        ),
      );

      // Act
      await startGame.execute(const StartGameRequest(seed: 99));
      await startGame.execute(const StartGameRequest(seed: 99));

      // Assert: the same first tray, from two separate matches.
      final first = match.held.first;
      final second = match.held.last;
      expect(
        second.copyState().tray.pieces.map((piece) => '$piece'),
        first.copyState().tray.pieces.map((piece) => '$piece'),
      );
      expect(identical(first, second), isFalse);
    });
  });
}
