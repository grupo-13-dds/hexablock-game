import 'package:application/use_cases/apply_move_request.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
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

  group('ApplyMoveUseCase', () {
    test('should_play_the_move_and_count_it_when_it_is_legal', () async {
      // Rule: ARC-03, FIT-10.
      // Arrange
      final session = await _startFit();

      // Act
      final result = await applyMove.execute(
        ApplyMoveRequest(session, testSolution.first),
      );

      // Assert
      expect(result.accepted, isTrue);
      expect(session.moves, 1);
      expect(session.copyState().board.cellCount, 3);
    });

    test(
      'should_refuse_the_move_with_the_rules_reason_when_it_is_illegal',
      () async {
        // Rule: ARC-03, FIT-05.
        // Arrange: a cell far outside the figure.
        final session = await _startFit();

        // Act
        final result = await applyMove.execute(
          ApplyMoveRequest(session, const FitPlacement(0, HexCoord(5, 5))),
        );

        // Assert: refused, with a reason, and nothing changed.
        expect(result.accepted, isFalse);
        expect(result.reason, isNotEmpty);
        expect(session.moves, 0);
        expect(session.copyState().board.cellCount, 0);
      },
    );
  });

  group('UndoMoveUseCase', () {
    test('should_take_the_last_move_back_when_a_move_was_played', () async {
      // Rule: FIT-09.
      // Arrange
      final session = await _startFit();
      await applyMove.execute(ApplyMoveRequest(session, testSolution.first));

      // Act
      final result = await undoMove.execute(session);

      // Assert: the board is empty again; undo never lowers the count.
      expect(result.accepted, isTrue);
      expect(session.copyState().board.cellCount, 0);
      expect(session.moves, 1);
      expect(session.canRedo, isTrue);
    });

    test('should_refuse_the_undo_when_no_move_was_played', () async {
      // Rule: FIT-09.
      // Arrange
      final session = await _startFit();

      // Act
      final result = await undoMove.execute(session);

      // Assert
      expect(result.accepted, isFalse);
      expect(result.reason, 'no move to undo');
    });
  });
}
