import 'package:application/i_use_case.dart';
import 'package:application/use_cases/open_game_use_case.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/engine/states/playing_state.dart';
import 'package:domain/geometry/hex_direction.dart';
import 'package:domain/shared/optional.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/slide_move.dart';
import 'package:test/test.dart';

import '../support/fake_active_match.dart';
import '../support/fake_saved_match_repository.dart';
import '../support/merge_match.dart';

/// A start that records the requests it was given and accepts them.
final class _FakeStart implements IUseCase<StartGameRequest, ActionResult> {
  final List<int> seeds = [];

  @override
  Future<ActionResult> execute(StartGameRequest input) async {
    seeds.add(input.seed);
    return const ActionResult.accepted();
  }
}

/// The use case opening Merge from [saves] into [match], or running [start].
OpenGameUseCase<MergeTile, SlideMove, MergeTile, MergeState, MergeSession>
_open(
  FakeSavedMatchRepository<SlideMove, MergeState> saves,
  FakeActiveMatch<MergeSession> match,
  _FakeStart start,
) => OpenGameUseCase(saves, mergeRecorder(FakeClock()), match, start);

void main() {
  group('OpenGameUseCase', () {
    test('should_start_a_new_match_when_nothing_is_kept', () async {
      // Rule: LIN-13, MRG-13.
      // Arrange
      final start = _FakeStart();
      final open = _open(
        FakeSavedMatchRepository<SlideMove, MergeState>(),
        FakeActiveMatch<MergeSession>(),
        start,
      );

      // Act
      await open.execute(const StartGameRequest(seed: 8));

      // Assert
      expect(start.seeds, [8]);
    });

    test('should_continue_the_kept_match_paused_when_one_is_kept', () async {
      // Rule: LIN-13, MRG-13.
      // Arrange
      final left = mergeMatchIn(const PlayingState())
        ..play(const SlideMove(HexDirection.east));
      final kept = mergeRecorder(FakeClock()).capture(left);
      final match = FakeActiveMatch<MergeSession>();
      final open = _open(
        FakeSavedMatchRepository<SlideMove, MergeState>(
          kept: Optional.of(kept),
        ),
        match,
        _FakeStart(),
      );

      // Act
      final result = await open.execute(const StartGameRequest(seed: 8));

      // Assert
      expect(result.accepted, isTrue);
      expect(match.current.phase, MatchPhase.paused);
      expect(match.current.moves, left.moves);
      expect(match.current.copyState().score, left.copyState().score);
    });

    test('should_not_start_a_new_match_when_one_is_kept', () async {
      // Rule: LIN-13, MRG-13.
      // Arrange
      final start = _FakeStart();
      final kept = mergeRecorder(
        FakeClock(),
      ).capture(mergeMatchIn(const PlayingState()));
      final open = _open(
        FakeSavedMatchRepository<SlideMove, MergeState>(
          kept: Optional.of(kept),
        ),
        FakeActiveMatch<MergeSession>(),
        start,
      );

      // Act
      await open.execute(const StartGameRequest(seed: 8));

      // Assert
      expect(start.seeds, isEmpty);
    });
  });
}
