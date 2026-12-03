import 'package:application/use_cases/session_observers.dart';
import 'package:domain/variants/merge/events/i_merge_event.dart';
import 'package:application/i_use_case.dart';
import 'package:application/ports/i_saved_match_repository.dart';
import 'package:application/use_cases/open_game_use_case.dart';
import 'package:application/use_cases/start_game_request.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/saved_match.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/engine/states/playing_state.dart';
import 'package:domain/geometry/hex_direction.dart';
import 'package:domain/shared/optional.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/slide_move.dart';
import 'package:domain/engine/events/i_match_event.dart';
import 'package:domain/engine/events/i_observer.dart';
import 'package:test/test.dart';

import '../support/fake_active_match.dart';
import '../support/fake_observer.dart';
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

/// A saved-match port whose load fails the way a save that parses but
/// cannot be rebuilt does, and that records every clear.
final class _FakeBrokenSaves
    implements ISavedMatchRepository<SlideMove, MergeState> {
  _FakeBrokenSaves({this.clearFails = false});

  /// Whether forgetting the save fails too, as a locked file would.
  final bool clearFails;

  int clears = 0;

  @override
  Future<Optional<SavedMatch<SlideMove, MergeState>>> load() async =>
      throw StateError('not a Merge board');

  @override
  Future<void> save(SavedMatch<SlideMove, MergeState> savedMatch) async {}

  @override
  Future<void> clear() async {
    clears++;
    if (clearFails) throw StateError('the file is locked');
  }
}

/// The use case opening Merge from [saves] into [match], or running [start].
OpenGameUseCase<
  MergeTile,
  SlideMove,
  MergeTile,
  MergeState,
  IMergeEvent,
  MergeSession
>
_open(
  ISavedMatchRepository<SlideMove, MergeState> saves,
  FakeActiveMatch<MergeSession> match,
  _FakeStart start,
) => OpenGameUseCase(
  saves,
  mergeConverter(FakeClock()),
  match,
  start,
  SessionObservers(turns: const [], match: const [], failures: const []),
);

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
      final kept = mergeConverter(FakeClock()).capture(left);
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

    test('should_tell_the_observers_when_the_kept_match_goes_on', () async {
      // Rule: PAT-10, MRG-13.
      // Arrange
      final left = mergeMatchIn(const PlayingState())
        ..play(const SlideMove(HexDirection.east));
      final kept = mergeConverter(FakeClock()).capture(left);
      final match = FakeActiveMatch<MergeSession>();
      final matchEvents = FakeObserver<IMatchEvent>();
      final open = OpenGameUseCase(
        FakeSavedMatchRepository<SlideMove, MergeState>(
          kept: Optional.of(kept),
        ),
        mergeConverter(FakeClock()),
        match,
        _FakeStart(),
        SessionObservers(
          turns: const <IObserver<IMergeEvent>>[],
          match: [matchEvents],
          failures: const [],
        ),
      );

      // Act
      await open.execute(const StartGameRequest(seed: 8));
      match.current.resume();

      // Assert
      expect(matchEvents.names, ['MatchResumed']);
    });

    test('should_not_start_a_new_match_when_one_is_kept', () async {
      // Rule: LIN-13, MRG-13.
      // Arrange
      final start = _FakeStart();
      final kept = mergeConverter(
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

    test(
      'should_start_a_new_match_when_the_kept_match_cannot_be_rebuilt',
      () async {
        // Rule: LIN-13, MRG-13.
        // Arrange
        final start = _FakeStart();
        final open = _open(
          _FakeBrokenSaves(),
          FakeActiveMatch<MergeSession>(),
          start,
        );

        // Act
        final result = await open.execute(const StartGameRequest(seed: 8));

        // Assert
        expect(result.accepted, isTrue);
        expect(start.seeds, [8]);
      },
    );

    test('should_forget_the_kept_match_when_it_cannot_be_rebuilt', () async {
      // Rule: LIN-13, MRG-13.
      // Arrange
      final saves = _FakeBrokenSaves();
      final open = _open(saves, FakeActiveMatch<MergeSession>(), _FakeStart());

      // Act
      await open.execute(const StartGameRequest(seed: 8));

      // Assert
      expect(saves.clears, 1);
    });

    test(
      'should_start_a_new_match_when_forgetting_the_broken_save_fails',
      () async {
        // Rule: LIN-13, MRG-13.
        // Arrange
        final start = _FakeStart();
        final open = _open(
          _FakeBrokenSaves(clearFails: true),
          FakeActiveMatch<MergeSession>(),
          start,
        );

        // Act
        final result = await open.execute(const StartGameRequest(seed: 8));

        // Assert
        expect(result.accepted, isTrue);
        expect(start.seeds, [8]);
      },
    );
  });
}
