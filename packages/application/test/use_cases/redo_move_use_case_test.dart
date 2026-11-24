import 'package:application/use_cases/apply_move_request.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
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

import 'fit_test_level.dart';

/// A clock that never moves, so a test's match has no playing time.
final class _FakeClock implements IClock {
  @override
  Duration now() => Duration.zero;
}

/// A started Fit match of [testLevel].
Future<UndoableGameSession<PieceId, FitPlacement, FitState>> _startFit() =>
    StartGameUseCase(
      FitFactory(testLevel(), const HexGeometry()),
      _FakeClock(),
    ).execute(const StartGameRequest(seed: 1));

void main() {
  final applyMove = ApplyMoveUseCase<PieceId, FitPlacement, FitState>();
  const undoMove = UndoMoveUseCase();
  const redoMove = RedoMoveUseCase();

  group('RedoMoveUseCase', () {
    test(
      'should_put_the_move_back_without_counting_it_when_it_was_undone',
      () async {
        // Rule: FIT-09, FIT-10.
        // Arrange
        final session = await _startFit();
        await applyMove.execute(ApplyMoveRequest(session, testSolution.first));
        await undoMove.execute(session);

        // Act
        final result = await redoMove.execute(session);

        // Assert: the piece is back; redo does not raise the count.
        expect(result.accepted, isTrue);
        expect(session.copyState().board.cellCount, 3);
        expect(session.moves, 1);
        expect(session.canRedo, isFalse);
      },
    );

    test('should_refuse_the_redo_when_no_move_was_undone', () async {
      // Rule: FIT-09.
      // Arrange
      final session = await _startFit();
      await applyMove.execute(ApplyMoveRequest(session, testSolution.first));

      // Act
      final result = await redoMove.execute(session);

      // Assert
      expect(result.accepted, isFalse);
      expect(result.reason, 'no move to redo');
      expect(session.copyState().board.cellCount, 3);
    });
  });
}
