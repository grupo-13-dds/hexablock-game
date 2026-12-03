import 'package:application/use_cases/session_observers.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/variants/fit/events/i_fit_event.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/current_match_request.dart';
import 'package:application/use_cases/read_match_use_case.dart';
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

void main() {
  group('ReadMatchUseCase', () {
    test('should_give_the_snapshot_of_the_held_match_when_read', () async {
      // Rule: ARC-03, FIT-10, FIT-11.
      // Arrange: one placement played, 5 s on the clock.
      final clock = _FakeClock();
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
      await ApplyMoveUseCase<PieceId, FitPlacement, FitState, IFitEvent>(
        match,
      ).execute(testSolution.first);
      clock.time = const Duration(seconds: 5);
      final readMatch =
          ReadMatchUseCase<PieceId, FitPlacement, FitState, IFitEvent>(match);

      // Act
      final snapshot = await readMatch.execute(const CurrentMatchRequest());

      // Assert: the state, the phase, the moves and the time, as they are.
      expect(snapshot.state.board.cellCount, 3);
      expect(snapshot.phase, MatchPhase.playing);
      expect(snapshot.moves, 1);
      expect(snapshot.elapsed, const Duration(seconds: 5));
    });

    test('should_give_a_copy_of_the_state_when_read', () async {
      // Rule: ARC-03.
      // Arrange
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
      final readMatch =
          ReadMatchUseCase<PieceId, FitPlacement, FitState, IFitEvent>(match);
      final snapshot = await readMatch.execute(const CurrentMatchRequest());

      // Act: a move played after the read.
      await ApplyMoveUseCase<PieceId, FitPlacement, FitState, IFitEvent>(
        match,
      ).execute(testSolution.first);

      // Assert: the snapshot read before it does not change.
      expect(snapshot.state.board.cellCount, 0);
    });
  });
}
