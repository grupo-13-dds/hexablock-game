import 'package:adapters/presenters/cell_key.dart';
import 'package:application/use_cases/session_observers.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/variants/fit/events/i_fit_event.dart';
import 'package:adapters/presenters/fit/fit_view_model_mapper.dart';
import 'package:adapters/presenters/phase_view.dart';
import 'package:adapters/presenters/hex_board_layout.dart';
import 'package:adapters/repositories/in_memory_active_match.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/geometry/hex_coord.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/geometry/shape_cell.dart';
import 'package:domain/geometry/shape_composite.dart';
import 'package:domain/shared/piece.dart';
import 'package:domain/variants/fit/fit_factory.dart';
import 'package:domain/variants/fit/fit_level.dart';
import 'package:domain/variants/fit/fit_placement.dart';
import 'package:domain/variants/fit/fit_state.dart';
import 'package:domain/variants/fit/piece_id.dart';
import 'package:domain/variants/fit/star_brackets.dart';
import 'package:application/use_cases/match_snapshot.dart';
import 'package:test/test.dart';

/// A clock that never moves.
final class _FakeClock implements IClock {
  @override
  Duration now() => Duration.zero;
}

const _geometry = HexGeometry();

final _mapper = FitViewModelMapper(
  const HexBoardLayout(),
  turns: _geometry.directions.length,
);

/// A straight piece of [length] cells along q, filled with [id].
Piece<PieceId> _line(int id, int length) => Piece<PieceId>(
  ShapeComposite([for (var q = 0; q < length; q++) ShapeCell(HexCoord(q, 0))]),
  PieceId(id),
);

/// Two rows of four cells, filled by four lines of two: one more piece than
/// the tray holds (FIT-04).
final _level = FitLevel(
  id: LevelId('mapper-test'),
  figure: const [
    HexCoord(0, 0), HexCoord(1, 0), HexCoord(2, 0), HexCoord(3, 0), //
    HexCoord(0, 1), HexCoord(1, 1), HexCoord(2, 1), HexCoord(3, 1),
  ],
  pieces: [_line(0, 2), _line(1, 2), _line(2, 2), _line(3, 2)],
  brackets: StarBrackets(
    minimumMoves: 4,
    secondMoveLimit: 6,
    firstTimeLimit: const Duration(seconds: 30),
    secondTimeLimit: const Duration(seconds: 60),
  ),
);

Future<UndoableGameSession<PieceId, FitPlacement, FitState, IFitEvent>>
_start() async {
  final match =
      InMemoryActiveMatch<
        UndoableGameSession<PieceId, FitPlacement, FitState, IFitEvent>
      >();
  await StartGameUseCase(
    FitFactory(_level, _geometry),
    _FakeClock(),
    match,
    SessionObservers(
      turns: const <IObserver<IFitEvent>>[],
      match: const [],
      failures: const [],
    ),
  ).execute(const StartGameRequest(seed: 0));
  return match.current;
}

void main() {
  group('FitViewModelMapper', () {
    test('should_give_one_cell_per_figure_cell_when_a_level_starts', () async {
      // Rule: FIT-01.
      // Arrange
      final session = await _start();

      // Act
      final view = _mapper.toViewModel(
        MatchSnapshot(
          state: session.copyState(),
          phase: session.phase,
          moves: 0,
          elapsed: Duration.zero,
        ),
      );

      // Assert
      expect(view.cells, hasLength(8));
    });

    test('should_offer_three_pieces_when_the_level_starts', () async {
      // Rule: FIT-04.
      // Arrange
      final session = await _start();

      // Act
      final view = _mapper.toViewModel(
        MatchSnapshot(
          state: session.copyState(),
          phase: session.phase,
          moves: 0,
          elapsed: Duration.zero,
        ),
      );

      // Assert
      expect(view.tray, hasLength(3));
    });

    test(
      'should_give_every_turn_of_a_piece_when_the_grid_is_hexagonal',
      () async {
        // Rule: FIT-06.
        // Arrange
        final session = await _start();

        // Act
        final view = _mapper.toViewModel(
          MatchSnapshot(
            state: session.copyState(),
            phase: session.phase,
            moves: 0,
            elapsed: Duration.zero,
          ),
        );

        // Assert: six turns, and a line turned once points another way.
        expect(
          [
            view.tray.first.length,
            view.tray.first[1].cells.last.center ==
                view.tray.first[0].cells.last.center,
          ],
          [6, false],
        );
      },
    );

    test(
      'should_fill_the_cells_with_the_piece_number_when_a_piece_is_placed',
      () async {
        // Rule: FIT-05.
        // Arrange
        final session = await _start();
        session.play(const FitPlacement(0, HexCoord(0, 0)));

        // Act
        final view = _mapper.toViewModel(
          MatchSnapshot(
            state: session.copyState(),
            phase: session.phase,
            moves: 0,
            elapsed: Duration.zero,
          ),
        );

        // Assert
        expect(view.fills, {
          const CellKey(HexCoord(0, 0)): 0,
          const CellKey(HexCoord(1, 0)): 0,
        });
      },
    );

    test(
      'should_give_the_stars_and_the_phase_when_a_state_is_mapped',
      () async {
        // Rule: FIT-14.
        // Arrange
        final state = (await _start()).copyState()..addPoints(3);

        // Act
        final view = _mapper.toViewModel(
          MatchSnapshot(
            state: state,
            phase: MatchPhase.victory,
            moves: 0,
            elapsed: Duration.zero,
          ),
        );

        // Assert
        expect([view.stars, view.phase], [3, PhaseView.won]);
      },
    );

    test('should_give_the_moves_and_the_time_when_a_state_is_mapped', () async {
      // Rule: FIT-10, FIT-11.
      // Arrange
      final state = (await _start()).copyState();

      // Act
      final view = _mapper.toViewModel(
        MatchSnapshot(
          state: state,
          phase: MatchPhase.playing,
          moves: 3,
          elapsed: const Duration(seconds: 42),
        ),
      );

      // Assert
      expect([view.moves, view.elapsed], [3, const Duration(seconds: 42)]);
    });
  });
}
