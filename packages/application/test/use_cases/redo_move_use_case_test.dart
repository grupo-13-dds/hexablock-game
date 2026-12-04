import 'package:application/use_cases/session_observers.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/variants/fit/events/i_fit_event.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/current_match_request.dart';
import 'package:application/use_cases/redo_move_use_case.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:application/use_cases/undo_move_use_case.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/undoable_game_session.dart';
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

/// The slot of a started Fit match of [testLevel], with its first
/// placement played.
Future<
  FakeActiveMatch<
    UndoableGameSession<PieceId, FitPlacement, FitState, IFitEvent>
  >
>
_startFitAndPlace() async {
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
  await ApplyMoveUseCase<PieceId, FitPlacement, FitState, IFitEvent>(
    match,
  ).execute(testSolution.first);
  return match;
}

void main() {
  group('RedoMoveUseCase', () {
    test(
      'should_put_the_move_back_without_counting_it_when_it_was_undone',
      () async {
        // Rule: FIT-09, FIT-10, APP-08.
        // Arrange
        final match = await _startFitAndPlace();
        await UndoMoveUseCase(match).execute(const CurrentMatchRequest());

        // Act
        final result = await RedoMoveUseCase(
          match,
        ).execute(const CurrentMatchRequest());

        // Assert: the piece is back; redo does not raise the count.
        expect(result.accepted, isTrue);
        expect(match.current.copyState().board.cellCount, 3);
        expect(match.current.moves, 1);
        expect(match.current.canRedo, isFalse);
      },
    );

    test('should_refuse_the_redo_when_no_move_was_undone', () async {
      // Rule: FIT-09, APP-08.
      // Arrange
      final match = await _startFitAndPlace();

      // Act
      final result = await RedoMoveUseCase(
        match,
      ).execute(const CurrentMatchRequest());

      // Assert
      expect(result.accepted, isFalse);
      expect(result.reason, 'no move to redo');
      expect(match.current.copyState().board.cellCount, 3);
    });
  });
}
