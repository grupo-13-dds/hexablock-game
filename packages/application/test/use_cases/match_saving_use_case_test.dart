import 'package:application/i_use_case.dart';
import 'package:application/use_cases/match_saving_use_case.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/states/game_over_state.dart';
import 'package:domain/engine/states/match_phase.dart';
import 'package:domain/engine/states/playing_state.dart';
import 'package:domain/engine/states/victory_state.dart';
import 'package:domain/variants/merge/merge_state.dart';
import 'package:domain/variants/merge/merge_tile.dart';
import 'package:domain/variants/merge/slide_move.dart';
import 'package:test/test.dart';

import '../support/fake_active_match.dart';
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

/// The decorator around [action], over a slot holding [session], saving
/// into [saves].
MatchSavingUseCase<
  int,
  MergeTile,
  SlideMove,
  MergeTile,
  MergeState,
  MergeSession
>
_saving(
  _FakeAction action,
  MergeSession session,
  FakeSavedMatchRepository<SlideMove, MergeState> saves,
) => MatchSavingUseCase(
  action,
  FakeActiveMatch<MergeSession>()..hold(session),
  mergeRecorder(FakeClock()),
  saves,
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
  });
}
