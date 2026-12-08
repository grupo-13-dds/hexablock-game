import 'package:adapters/presenters/cell_key.dart';
import 'package:application/use_cases/session_observers.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'dart:math';

import 'package:adapters/presenters/hex_board_layout.dart';
import 'package:adapters/presenters/i_board_layout.dart';
import 'package:adapters/presenters/lines/lines_view_model_mapper.dart';
import 'package:adapters/presenters/phase_view.dart';
import 'package:adapters/repositories/in_memory_active_match.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/variants/lines/events/i_lines_event.dart';
import 'package:domain/engine/game_session.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/geometry/i_coord.dart';
import 'package:domain/variants/lines/piece_color.dart';
import 'package:domain/variants/lines/lines_factory.dart';
import 'package:domain/variants/lines/lines_state.dart';
import 'package:domain/variants/lines/place_piece.dart';
import 'package:application/use_cases/match_snapshot.dart';
import 'package:test/test.dart';

/// A clock that never moves.
final class _FakeClock implements IClock {
  @override
  Duration now() => Duration.zero;
}

/// Draws every cell as a unit square, as a square grid's layout would, so
/// the tests show the mapper assumes no hexagons.
final class FakeSquareLayout implements IBoardLayout {
  @override
  List<Point<double>> cornersOf(ICoord cell) {
    final x = cell.components.first.toDouble();
    final y = cell.components.last.toDouble();
    return [Point(x, y), Point(x + 1, y), Point(x + 1, y + 1), Point(x, y + 1)];
  }
}

void main() {
  group('LinesViewModelMapper', () {
    test(
      'should_give_one_cell_per_board_cell_when_a_state_is_mapped',
      () async {
        // Arrange
        final state = await _startedState();
        const mapper = LinesViewModelMapper(HexBoardLayout());

        // Act
        final view = mapper.toViewModel(
          MatchSnapshot(
            state: state,
            phase: MatchPhase.playing,
            moves: 0,
            elapsed: Duration.zero,
          ),
        );

        // Assert
        expect(view.cells, hasLength(state.board.outline.size));
      },
    );

    test('should_give_the_color_of_a_cell_when_a_piece_fills_it', () async {
      // Arrange
      final state = await _startedState();
      final piece = state.tray.pieces.first;
      final anchor = state.board.outline.cells.firstWhere(
        (cell) => piece.cellsAt(cell).every(state.board.isEmpty),
      );
      for (final cell in piece.cellsAt(anchor)) {
        state.board.place(cell, piece.fill);
      }
      const mapper = LinesViewModelMapper(HexBoardLayout());

      // Act
      final view = mapper.toViewModel(
        MatchSnapshot(
          state: state,
          phase: MatchPhase.playing,
          moves: 0,
          elapsed: Duration.zero,
        ),
      );

      // Assert
      expect(view.fills[CellKey(anchor)], piece.fill.index);
    });

    test('should_give_the_playing_time_when_the_match_has_run', () async {
      // Arrange
      final state = await _startedState();
      const mapper = LinesViewModelMapper(HexBoardLayout());

      // Act
      final view = mapper.toViewModel(
        MatchSnapshot(
          state: state,
          phase: MatchPhase.playing,
          moves: 0,
          elapsed: const Duration(seconds: 75),
        ),
      );

      // Assert
      expect(view.elapsed, const Duration(seconds: 75));
    });

    test('should_give_the_tray_and_its_used_slots_when_mapped', () async {
      // Arrange
      final state = await _startedState();
      state.tray.use(1);
      const mapper = LinesViewModelMapper(HexBoardLayout());

      // Act
      final view = mapper.toViewModel(
        MatchSnapshot(
          state: state,
          phase: MatchPhase.playing,
          moves: 0,
          elapsed: Duration.zero,
        ),
      );

      // Assert
      expect(
        [view.tray.length, view.usedSlots],
        [
          3,
          {1},
        ],
      );
    });

    test('should_give_the_score_and_phase_when_mapped', () async {
      // Arrange
      final state = await _startedState()
        ..addPoints(42);
      const mapper = LinesViewModelMapper(HexBoardLayout());

      // Act
      final view = mapper.toViewModel(
        MatchSnapshot(
          state: state,
          phase: MatchPhase.paused,
          moves: 0,
          elapsed: Duration.zero,
        ),
      );

      // Assert
      expect([view.score, view.phase], [42, PhaseView.paused]);
    });

    test('should_give_the_streak_when_turns_in_a_row_cleared_lines', () async {
      // Rule: LIN-08.
      // Arrange
      final state = await _startedState()
        ..cleared(1)
        ..cleared(2);
      const mapper = LinesViewModelMapper(HexBoardLayout());

      // Act
      final view = mapper.toViewModel(
        MatchSnapshot(
          state: state,
          phase: MatchPhase.playing,
          moves: 0,
          elapsed: Duration.zero,
        ),
      );

      // Assert
      expect(view.streak, 2);
    });

    test('should_draw_hexagons_when_given_the_hex_layout', () async {
      // Arrange
      final state = await _startedState();
      const mapper = LinesViewModelMapper(HexBoardLayout());

      // Act
      final view = mapper.toViewModel(
        MatchSnapshot(
          state: state,
          phase: MatchPhase.playing,
          moves: 0,
          elapsed: Duration.zero,
        ),
      );

      // Assert
      expect(view.cells.map((c) => c.polygon.corners.length).toSet(), {6});
    });

    test('should_draw_squares_when_given_a_square_layout', () async {
      // Arrange
      final state = await _startedState();
      final mapper = LinesViewModelMapper(FakeSquareLayout());

      // Act
      final view = mapper.toViewModel(
        MatchSnapshot(
          state: state,
          phase: MatchPhase.playing,
          moves: 0,
          elapsed: Duration.zero,
        ),
      );

      // Assert
      expect(
        {
          ...view.cells.map((c) => c.polygon.corners.length),
          for (final piece in view.tray)
            ...piece.cells.map((c) => c.corners.length),
        },
        {4},
      );
    });
  });
}

Future<LinesState> _startedState() async {
  final match =
      InMemoryActiveMatch<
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
  return match.current.copyState();
}
