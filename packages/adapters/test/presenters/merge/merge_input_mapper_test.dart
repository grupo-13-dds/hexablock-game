import 'package:application/use_cases/session_observers.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:domain/variants/merge/events/i_merge_event.dart';
import 'dart:math';

import 'package:adapters/presenters/hex_board_layout.dart';
import 'package:adapters/presenters/merge/merge_input.dart';
import 'package:adapters/presenters/merge/merge_input_mapper.dart';
import 'package:adapters/presenters/merge/merge_view_model_mapper.dart';
import 'package:adapters/repositories/in_memory_active_match.dart';
import 'package:application/use_cases/match_snapshot.dart';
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
import 'package:test/test.dart';

/// A clock that never moves.
final class _FakeClock implements IClock {
  @override
  Duration now() => Duration.zero;
}

const _geometry = HexGeometry();

void main() {
  group('MergeInputMapper', () {
    test('should_slide_along_the_direction_at_the_index_when_mapped', () async {
      // Rule: MRG-03.
      // Arrange
      final mapper = MergeInputMapper(_geometry.directions);
      final state = await _startedState();

      // Act
      final move = mapper.toMove(const MergeInput(2), state);

      // Assert
      expect(move, SlideMove(_geometry.directions[2]));
    });

    test('should_slide_east_when_the_swipe_goes_right', () async {
      // Rule: MRG-03.
      // Arrange
      final state = await _startedState();
      final view =
          MergeViewModelMapper(
            const HexBoardLayout(),
            _geometry.directions,
          ).toViewModel(
            MatchSnapshot(
              state: state,
              phase: MatchPhase.playing,
              moves: 0,
              elapsed: Duration.zero,
            ),
          );
      final mapper = MergeInputMapper(_geometry.directions);

      // Act
      final move = mapper.toMove(
        MergeInput(view.nearestTo(const Point(40, 3))),
        state,
      );

      // Assert
      expect(move, const SlideMove(HexDirection.east));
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
