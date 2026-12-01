import 'package:application/i_use_case.dart';
import 'package:application/ports/i_saved_match_repository.dart';
import 'package:application/use_cases/match_saving_use_case.dart';
import 'package:application/use_cases/progress_saving_use_case.dart';
import 'package:application/use_cases/retrying_progress_save_use_case.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/match_record.dart';
import 'package:domain/engine/states/game_over_state.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/engine/states/playing_state.dart';
import 'package:domain/engine/states/victory_state.dart';
import 'package:domain/shared/optional.dart';
import 'package:domain/shared/progress.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/slide_move.dart';
import 'package:test/test.dart';

import '../support/fake_active_match.dart';
import '../support/fake_logger.dart';
import '../support/fake_saved_match_repository.dart';
import '../support/merge_match.dart';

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

/// A progress save that always fails, as a full disk would.
/// A progress save on a full disk: every save fails.
final class _FakeFullDiskSave implements IUseCase<GameResult, Progress> {
  @override
  Future<Progress> execute(GameResult input) async =>
      throw StateError('no space left');
}

final class _FakeFailingProgressSave
    implements IUseCase<GameResult, Optional<Progress>> {
  @override
  Future<Optional<Progress>> execute(GameResult input) async =>
      throw StateError('progress disk full');
}

/// A saved-match port whose every save and clear fails, as a full disk or
/// a refused permission would.
final class _FakeFailingSaves
    implements ISavedMatchRepository<SlideMove, MergeState> {
  @override
  Future<Optional<MatchRecord<SlideMove, MergeState>>> load() async =>
      const Optional.none();

  @override
  Future<void> save(MatchRecord<SlideMove, MergeState> record) async =>
      throw StateError('disk full');

  @override
  Future<void> clear() async => throw StateError('disk full');
}

/// The decorator around [action], over a slot holding [session], saving
/// into [saves] and logging into [logger].
MatchSavingUseCase<
  int,
  MergeTile,
  SlideMove,
  MergeTile,
  MergeState,
  MergeSession
>
_saving(
  IUseCase<int, ActionResult> action,
  MergeSession session,
  ISavedMatchRepository<SlideMove, MergeState> saves,
  FakeLogger logger,
) => MatchSavingUseCase(
  action,
  FakeActiveMatch<MergeSession>()..hold(session),
  mergeRecorder(FakeClock()),
  saves,
  logger,
);

void main() {
  group('MatchSavingUseCase', () {
    test('should_save_the_match_when_the_action_is_accepted', () async {
      // Rule: LIN-13, MRG-13.
      // Arrange
      final saves = FakeSavedMatchRepository<SlideMove, MergeState>();
      final saving = _saving(
        _FakeAction(const ActionResult.accepted()),
        mergeMatchIn(const PlayingState()),
        saves,
        FakeLogger(),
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
        FakeLogger(),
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
        FakeLogger(),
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
        FakeLogger(),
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
        FakeLogger(),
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
        FakeLogger(),
      );

      // Act
      final result = await saving.execute(1);

      // Assert
      expect(result, same(accepted));
    });

    test('should_log_the_failure_when_the_save_fails', () async {
      // Rule: LIN-13, MRG-13.
      // Arrange
      final logger = FakeLogger();
      final saving = _saving(
        _FakeAction(const ActionResult.accepted()),
        mergeMatchIn(const PlayingState()),
        _FakeFailingSaves(),
        logger,
      );

      // Act
      await saving.execute(1);

      // Assert
      expect(logger.messages.single, contains('StateError'));
      expect(logger.messages.single, isNot(contains('disk full')));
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
          FakeLogger(),
        );

        // Act
        final result = await saving.execute(1);

        // Assert
        expect(result, same(accepted));
      },
    );

    test('should_write_nothing_when_the_action_inside_throws', () async {
      // Rule: LIN-13, MRG-13.
      // Arrange
      final saves = FakeSavedMatchRepository<SlideMove, MergeState>();
      final action = _saving(
        ProgressSavingUseCase(
          _FakeAction(
            ActionResult.ended(
              const GameResult(300, true, Duration(seconds: 42)),
            ),
          ),
          _FakeFailingProgressSave(),
        ),
        mergeMatchIn(const VictoryState()),
        saves,
        FakeLogger(),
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
          ProgressSavingUseCase(
            _FakeAction(
              ActionResult.ended(
                const GameResult(300, false, Duration(seconds: 42)),
              ),
            ),
            RetryingProgressSaveUseCase(_FakeFullDiskSave(), FakeLogger()),
          ),
          mergeMatchIn(const GameOverState()),
          saves,
          FakeLogger(),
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
