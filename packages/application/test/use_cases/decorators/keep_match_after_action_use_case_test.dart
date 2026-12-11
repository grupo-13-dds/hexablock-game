import 'package:application/i_use_case.dart';
import 'package:application/ports/i_saved_match_repository.dart';
import 'package:application/use_cases/decorators/keep_match_after_action_use_case.dart';
import 'package:application/use_cases/keep_match_use_case.dart';
import 'package:application/use_cases/decorators/save_progress_on_match_end_use_case.dart';
import 'package:application/use_cases/decorators/retry_progress_save_use_case.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/saved_match.dart';
import 'package:domain/engine/states/game_over_state.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/engine/states/playing_state.dart';
import 'package:domain/engine/states/victory_state.dart';
import 'package:domain/shared/optional.dart';
import 'package:domain/shared/progress.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/slide_move.dart';
import 'package:test/test.dart';

import '../../support/fake_active_match.dart';
import '../../support/fake_pending_saves.dart';
import '../../support/fake_saved_match_repository.dart';
import '../../support/merge_match.dart';

/// An action that gives back the result it was given, and counts its runs.
final class _FakeAction implements IUseCase<int, ActionResult> {
  _FakeAction(this._result);

  final ActionResult _result;
  int runs = 0;

  @override
  Future<ActionResult> execute(int input) async {
    runs++;
    return _result;
  }
}

/// A progress save on a full disk: every save fails.
final class _FakeFullDiskSave implements IUseCase<GameResult, Progress> {
  @override
  Future<Progress> execute(GameResult input) async =>
      throw StateError('no space left');
}

/// A move with a bug: it throws after the match changed.
final class _FakeBuggyAction implements IUseCase<int, ActionResult> {
  @override
  Future<ActionResult> execute(int input) async =>
      throw StateError('a bug in the move');
}

/// A saved-match port whose every save and clear fails, as a full disk or
/// a refused permission would.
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

/// The decorator around [action], keeping the match of a slot holding
/// [session] into [saves].
KeepMatchAfterActionUseCase<int> _saving(
  IUseCase<int, ActionResult> action,
  MergeSession session,
  ISavedMatchRepository<SlideMove, MergeState> saves,
) => KeepMatchAfterActionUseCase(
  action,
  KeepMatchUseCase(
    FakeActiveMatch<MergeSession>()..replace(session),
    mergeConverter(FakeClock()),
    saves,
  ),
);

void main() {
  group('KeepMatchAfterActionUseCase', () {
    test('should_save_the_match_when_the_action_is_accepted', () async {
      // Rule: LIN-13, MRG-13.
      // Arrange
      final saves = FakeSavedMatchRepository<SlideMove, MergeState>();
      final saving = _saving(
        _FakeAction(const ActionResult.accepted()),
        mergeMatchIn(const PlayingState()),
        saves,
      );

      // Act
      await saving.execute(1);

      // Assert
      expect(saves.calls, ['save']);
      expect(saves.saved.single.phase, MatchPhase.playing);
    });

    test('should_save_nothing_when_the_action_is_refused', () async {
      // Arrange
      final saves = FakeSavedMatchRepository<SlideMove, MergeState>();
      final saving = _saving(
        _FakeAction(const ActionResult.rejected('not now')),
        mergeMatchIn(const PlayingState()),
        saves,
      );

      // Act
      await saving.execute(1);

      // Assert
      expect(saves.calls, isEmpty);
    });

    test('should_forget_the_match_when_the_action_won_it', () async {
      // Rule: MRG-14.
      // Arrange
      final saves = FakeSavedMatchRepository<SlideMove, MergeState>();
      final saving = _saving(
        _FakeAction(const ActionResult.accepted()),
        mergeMatchIn(const VictoryState()),
        saves,
      );

      // Act
      await saving.execute(1);

      // Assert
      expect(saves.calls, ['clear']);
    });

    test('should_keep_the_match_when_the_action_lost_it', () async {
      // Rule: LIN-14, MRG-14.
      // Arrange
      final saves = FakeSavedMatchRepository<SlideMove, MergeState>();
      final saving = _saving(
        _FakeAction(const ActionResult.accepted()),
        mergeMatchIn(const GameOverState()),
        saves,
      );

      // Act
      await saving.execute(1);

      // Assert
      expect(saves.saved.single.phase, MatchPhase.gameOver);
    });

    test('should_give_back_the_action_result_when_it_saves', () async {
      // Arrange
      const refused = ActionResult.rejected('not now');
      final action = _FakeAction(refused);
      final saving = _saving(
        action,
        mergeMatchIn(const PlayingState()),
        FakeSavedMatchRepository<SlideMove, MergeState>(),
      );

      // Act
      final result = await saving.execute(1);

      // Assert
      expect(result, same(refused));
      expect(action.runs, 1);
    });

    test('should_give_back_the_accepted_result_when_the_save_fails', () async {
      // Rule: LIN-13, MRG-13.
      // Arrange
      const accepted = ActionResult.accepted();
      final saving = _saving(
        _FakeAction(accepted),
        mergeMatchIn(const PlayingState()),
        _FakeFailingSaves(),
      );

      // Act
      final result = await saving.execute(1);

      // Assert
      expect(result, same(accepted));
    });

    test(
      'should_give_back_the_accepted_result_when_forgetting_a_won_match_fails',
      () async {
        // Rule: MRG-13, MRG-14.
        // Arrange
        const accepted = ActionResult.accepted();
        final saving = _saving(
          _FakeAction(accepted),
          mergeMatchIn(const VictoryState()),
          _FakeFailingSaves(),
        );

        // Act
        final result = await saving.execute(1);

        // Assert
        expect(result, same(accepted));
      },
    );

    test('should_write_nothing_when_the_move_has_a_bug', () async {
      // Rule: LIN-13, MRG-13.
      // Arrange
      final saves = FakeSavedMatchRepository<SlideMove, MergeState>();
      final action = _saving(
        _FakeBuggyAction(),
        mergeMatchIn(const VictoryState()),
        saves,
      );

      // Act
      final run = action.execute(7);

      // Assert
      await expectLater(run, throwsA(isA<StateError>()));
      expect(saves.calls, isEmpty);
    });

    test(
      'should_keep_a_lost_match_when_its_progress_cannot_be_saved_yet',
      () async {
        // Rule: LIN-13, MRG-13.
        // Arrange
        final saves = FakeSavedMatchRepository<SlideMove, MergeState>();
        final action = _saving(
          SaveProgressOnMatchEndUseCase(
            _FakeAction(
              ActionResult.ended(
                const GameResult(300, false, Duration(seconds: 42)),
              ),
            ),
            RetryProgressSaveUseCase(_FakeFullDiskSave(), FakePendingSaves()),
          ),
          mergeMatchIn(const GameOverState()),
          saves,
        );

        // Act
        final result = await action.execute(7);

        // Assert
        expect(
          [result.accepted, saves.calls],
          [
            true,
            ['save'],
          ],
        );
      },
    );
  });
}
