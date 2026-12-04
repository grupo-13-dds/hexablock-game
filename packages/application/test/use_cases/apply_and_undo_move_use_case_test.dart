import 'package:application/use_cases/session_observers.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/variants/fit/events/i_fit_event.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/current_match_request.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:application/use_cases/undo_move_use_case.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/fit/fit_factory.dart';
import 'package:domain/variants/fit/fit_placement.dart';
import 'package:domain/variants/fit/fit_state.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:test/test.dart';

import '../support/fake_active_match.dart';
import 'fit_test_level.dart';

/// A clock that never moves, so a test's match has no playing time.
final class _FakeClock implements IClock {
  @override
  Duration now() => Duration.zero;
}

/// The slot of a started Fit match of [testLevel].
Future<
  FakeActiveMatch<
    UndoableGameSession<PieceId, FitPlacement, FitState, IFitEvent>
  >
>
_startFit() async {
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
  return match;
}

void main() {
  group('ApplyMoveUseCase', () {
    test('should_play_the_move_and_count_it_when_it_is_legal', () async {
      // Rule: ARC-03, FIT-10.
      // Arrange
      final match = await _startFit();
      final applyMove =
          ApplyMoveUseCase<PieceId, FitPlacement, FitState, IFitEvent>(match);

      // Act
      final result = await applyMove.execute(testSolution.first);

      // Assert
      expect(result.accepted, isTrue);
      expect(match.current.moves, 1);
      expect(match.current.copyState().board.cellCount, 3);
    });

    test(
      'should_refuse_the_move_with_the_rules_reason_when_it_is_illegal',
      () async {
        // Rule: ARC-03, FIT-05.
        // Arrange: a cell far outside the figure.
        final match = await _startFit();
        final applyMove =
            ApplyMoveUseCase<PieceId, FitPlacement, FitState, IFitEvent>(match);

        // Act
        final result = await applyMove.execute(
          const FitPlacement(0, HexCoord(5, 5)),
        );

        // Assert: refused, with a reason, and nothing changed.
        expect(result.accepted, isFalse);
        expect(result.reason, isNotEmpty);
        expect(match.current.moves, 0);
        expect(match.current.copyState().board.cellCount, 0);
      },
    );
  });

  group('UndoMoveUseCase', () {
    test('should_take_the_last_move_back_when_a_move_was_played', () async {
      // Rule: FIT-09, APP-08.
      // Arrange
      final match = await _startFit();
      await ApplyMoveUseCase<PieceId, FitPlacement, FitState, IFitEvent>(
        match,
      ).execute(testSolution.first);

      // Act
      final result = await UndoMoveUseCase(
        match,
      ).execute(const CurrentMatchRequest());

      // Assert: the board is empty again; undo never lowers the count.
      expect(result.accepted, isTrue);
      expect(match.current.copyState().board.cellCount, 0);
      expect(match.current.moves, 1);
      expect(match.current.canRedo, isTrue);
    });

    test('should_refuse_the_undo_when_no_move_was_played', () async {
      // Rule: FIT-09, APP-08.
      // Arrange
      final match = await _startFit();

      // Act
      final result = await UndoMoveUseCase(
        match,
      ).execute(const CurrentMatchRequest());

      // Assert
      expect(result.accepted, isFalse);
      expect(result.reason, 'no move to undo');
    });
  });
}
