import 'package:application/ports/i_saved_match_repository.dart';
import 'package:application/use_cases/current_match_request.dart';
import 'package:application/use_cases/keep_match_use_case.dart';
import 'package:domain/engine/saved_match.dart';
import 'package:domain/engine/states/game_over_state.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/shared/optional.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/slide_move.dart';
import 'package:test/test.dart';

import '../support/fake_active_match.dart';
import '../support/fake_saved_match_repository.dart';
import '../support/merge_match.dart';

/// A saved-match port whose every save fails, as a full disk would.
final class _FakeFailingSaves
    implements ISavedMatchRepository<SlideMove, MergeState> {
  @override
  Future<Optional<SavedMatch<SlideMove, MergeState>>> load() async =>
      const Optional.none();

  @override
  Future<void> save(SavedMatch<SlideMove, MergeState> savedMatch) async =>
      throw StateError('disk full');

  @override
  Future<void> clear() async => throw StateError('disk full');
}

void main() {
  group('KeepMatchUseCase', () {
    test('should_give_back_the_phase_when_it_keeps_the_match', () async {
      // Rule: LIN-14, MRG-14.
      // Arrange
      final saves = FakeSavedMatchRepository<SlideMove, MergeState>();
      final keep = KeepMatchUseCase(
        FakeActiveMatch<MergeSession>()
          ..replace(mergeMatchIn(const GameOverState())),
        mergeConverter(FakeClock()),
        saves,
      );

      // Act
      final phase = await keep.execute(const CurrentMatchRequest());

      // Assert
      expect(
        [phase, saves.calls],
        [
          MatchPhase.gameOver,
          ['save'],
        ],
      );
    });

    test('should_throw_the_failure_when_the_save_fails', () async {
      // Rule: LIN-13, MRG-13.
      // Arrange
      final keep = KeepMatchUseCase(
        FakeActiveMatch<MergeSession>()
          ..replace(mergeMatchIn(const GameOverState())),
        mergeConverter(FakeClock()),
        _FakeFailingSaves(),
      );

      // Act
      final keeping = keep.execute(const CurrentMatchRequest());

      // Assert: the failure goes on, for the LoggedUseCase around it.
      await expectLater(keeping, throwsStateError);
    });
  });
}
