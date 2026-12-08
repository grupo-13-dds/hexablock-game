import 'package:adapters/presenters/cell_key.dart';
import 'package:application/use_cases/session_observers.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/variants/merge/events/i_merge_event.dart';
import 'dart:math';

import 'package:adapters/presenters/hex_board_layout.dart';
import 'package:adapters/presenters/merge/merge_view_model_mapper.dart';
import 'package:adapters/presenters/phase_view.dart';
import 'package:adapters/repositories/in_memory_active_match.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:application/use_cases/start_game_use_case.dart';
import 'package:domain/contracts/i_clock.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/engine/undoable_game_session.dart';
import 'package:domain/geometry/hex_direction.dart';
import 'package:domain/geometry/hex_geometry.dart';
import 'package:domain/variants/merge/merge_factory.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/slide_move.dart';
import 'package:application/use_cases/match_snapshot.dart';
import 'package:test/test.dart';

/// A clock that never moves.
final class _FakeClock implements IClock {
  @override
  Duration now() => Duration.zero;
}

const _geometry = HexGeometry();

final _mapper = MergeViewModelMapper(
  const HexBoardLayout(),
  _geometry.directions,
);

void main() {
  group('MergeViewModelMapper', () {
    test('should_give_nineteen_cells_when_a_match_starts', () async {
      // Rule: MRG-01.
      // Arrange
      final state = await _startedState();

      // Act
      final view = _mapper.toViewModel(
        MatchSnapshot(
          state: state,
          phase: MatchPhase.playing,
          moves: 0,
          elapsed: Duration.zero,
        ),
      );

      // Assert
      expect(view.cells, hasLength(19));
    });

    test('should_give_two_tiles_when_a_match_starts', () async {
      // Rule: MRG-06.
      // Arrange
      final state = await _startedState();

      // Act
      final view = _mapper.toViewModel(
        MatchSnapshot(
          state: state,
          phase: MatchPhase.playing,
          moves: 0,
          elapsed: Duration.zero,
        ),
      );

      // Assert
      expect(view.tiles, hasLength(2));
    });

    test('should_give_the_number_of_a_tile_when_a_cell_holds_one', () async {
      // Arrange
      final state = await _startedState();
      final empty = state.board.emptyCoords.first;
      state.board.place(empty, MergeTile(64));

      // Act
      final view = _mapper.toViewModel(
        MatchSnapshot(
          state: state,
          phase: MatchPhase.playing,
          moves: 0,
          elapsed: Duration.zero,
        ),
      );

      // Assert
      expect(view.tiles[CellKey(empty)], 64);
    });

    test('should_give_one_direction_per_grid_direction_when_mapped', () async {
      // Rule: MRG-03.
      // Arrange
      final state = await _startedState();

      // Act
      final view = _mapper.toViewModel(
        MatchSnapshot(
          state: state,
          phase: MatchPhase.playing,
          moves: 0,
          elapsed: Duration.zero,
        ),
      );

      // Assert
      expect(view.directions.map((d) => d.index).toList(), [
        for (var i = 0; i < _geometry.directions.length; i++) i,
      ]);
    });

    test(
      'should_point_east_to_the_right_when_the_layout_is_hexagonal',
      () async {
        // Arrange
        final state = await _startedState();

        // Act
        final east = _mapper
            .toViewModel(
              MatchSnapshot(
                state: state,
                phase: MatchPhase.playing,
                moves: 0,
                elapsed: Duration.zero,
              ),
            )
            .directions[_geometry.directions.indexOf(HexDirection.east)];

        // Assert
        expect([east.vector.x > 0, east.vector.y.abs() < 1e-9], [true, true]);
      },
    );

    test(
      'should_give_the_score_and_the_phase_when_a_state_is_mapped',
      () async {
        // Arrange
        final state = await _startedState()
          ..addPoints(128);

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
        expect([view.score, view.phase], [128, PhaseView.won]);
      },
    );

    test('should_give_the_playing_time_when_the_match_has_run', () async {
      // Arrange
      final state = await _startedState();

      // Act
      final view = _mapper.toViewModel(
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

    test('should_pick_east_when_the_swipe_points_right', () async {
      // Rule: MRG-03.
      // Arrange
      final view = _mapper.toViewModel(
        MatchSnapshot(
          state: await _startedState(),
          phase: MatchPhase.playing,
          moves: 0,
          elapsed: Duration.zero,
        ),
      );

      // Act
      final picked = view.nearestTo(const Point(40, 3));

      // Assert
      expect(_geometry.directions[picked], HexDirection.east);
    });

    test('should_pick_north_west_when_the_swipe_points_up_and_left', () async {
      // Rule: MRG-03.
      // Arrange
      final view = _mapper.toViewModel(
        MatchSnapshot(
          state: await _startedState(),
          phase: MatchPhase.playing,
          moves: 0,
          elapsed: Duration.zero,
        ),
      );

      // Act
      final picked = view.nearestTo(const Point(-20, -35));

      // Assert
      expect(_geometry.directions[picked], HexDirection.northWest);
    });
  });
}

Future<MergeState> _startedState() async {
  final match =
      InMemoryActiveMatch<
        UndoableGameSession<MergeTile, SlideMove, MergeState, IMergeEvent>
      >();
  await StartGameUseCase(
    const MergeFactory(_geometry),
    _FakeClock(),
    match,
    SessionObservers(
      turns: const <IObserver<IMergeEvent>>[],
      match: const [],
      failures: const [],
    ),
  ).execute(const StartGameRequest(seed: 3));
  return match.current.copyState();
}
