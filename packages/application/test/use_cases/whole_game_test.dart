import 'package:application/use_cases/session_observers.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/variants/fit/events/i_fit_event.dart';
import 'package:domain/variants/merge/events/i_merge_event.dart';
import 'package:application/use_cases/apply_move_use_case.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/variants/lines/events/i_lines_event.dart';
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
import 'package:domain/variants/merge/merge_factory.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/slide_move.dart';
import 'package:test/test.dart';

import '../support/fake_active_match.dart';
import 'fit_test_level.dart';

/// A clock that never moves, so a test's match has no playing time.
final class _FakeClock implements IClock {
  @override
  Duration now() => Duration.zero;
}

/// More moves than any of these matches needs, so a broken match fails the
/// test instead of looping forever.
const int _moveLimit = 2000;

void main() {
  group('A whole game through the use cases', () {
    test('should_win_a_fit_level_when_its_solution_is_played', () async {
      // Rule: FIT-07.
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
      final applyMove =
          ApplyMoveUseCase<PieceId, FitPlacement, FitState, IFitEvent>(match);

      // Act
      for (final move in testSolution) {
        await applyMove.execute(move);
      }
      final session = match.current;

      // Assert
      expect(session.phase, MatchPhase.victory);
      expect(session.moves, testSolution.length);
    });

    test(
      'should_end_a_lines_game_when_moves_are_played_until_nothing_fits',
      () async {
        // Rule: LIN-09.
        // Arrange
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
        final session = match.current;
        final applyMove =
            ApplyMoveUseCase<PieceColor, PlacePiece, LinesState, ILinesEvent>(
              match,
            );

        // Act: play the first legal placement, again and again.
        var played = 0;
        while (session.phase == MatchPhase.playing && played < _moveLimit) {
          final state = session.copyState();
          var accepted = false;
          for (
            var slot = 0;
            slot < state.tray.pieces.length && !accepted;
            slot++
          ) {
            if (state.tray.isUsed(slot)) continue;
            for (final cell in state.board.outline.cells) {
              final move = PlacePiece(slot, cell);
              final result = await applyMove.execute(move);
              if (result.accepted) {
                accepted = true;
                break;
              }
            }
          }
          if (!accepted) break;
          played++;
        }

        // Assert: the match ended on its own, as LIN-09 says.
        expect(session.phase, MatchPhase.gameOver);
        expect(session.moves, played);
      },
    );

    test(
      'should_end_a_merge_game_when_slides_are_played_until_none_changes_the_board',
      () async {
        // Rule: MRG-08, MRG-09.
        // Arrange
        final match =
            FakeActiveMatch<
              UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>
            >();
        await StartGameUseCase(
          const MergeFactory(HexGeometry()),
          _FakeClock(),
          match,
          SessionObservers(
            turns: const <IObserver<IMergeEvent>>[],
            match: const [],
            failures: const [],
          ),
        ).execute(const StartGameRequest(seed: 3));
        final session = match.current;
        final applyMove =
            ApplyMoveUseCase<MergeTile, SlideMove, MergeState, IMergeEvent>(
              match,
            );

        // Act: slide in the first direction that changes the board, again
        // and again.
        var played = 0;
        while (session.phase == MatchPhase.playing && played < _moveLimit) {
          var accepted = false;
          for (final direction in const HexGeometry().directions) {
            final result = await applyMove.execute(SlideMove(direction));
            if (result.accepted) {
              accepted = true;
              break;
            }
          }
          if (!accepted) break;
          played++;
        }

        // Assert: the match ended on its own, won or lost.
        expect(session.phase, anyOf(MatchPhase.gameOver, MatchPhase.victory));
        expect(session.moves, played);
      },
    );
  });
}
