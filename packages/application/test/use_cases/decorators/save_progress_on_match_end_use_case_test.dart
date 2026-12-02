import 'package:application/i_use_case.dart';
import 'package:application/use_cases/decorators/save_progress_on_match_end_use_case.dart';
import 'package:domain/engine/action_result.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/shared/optional.dart';
import 'package:domain/shared/progress.dart';
import 'package:test/test.dart';

/// An action that gives back the result it was given, and counts its runs.
final class _FakeAction implements IUseCase<int, ActionResult> {
  _FakeAction(this._result);

  final ActionResult _result;
  final List<int> inputs = [];

  @override
  Future<ActionResult> execute(int input) async {
    inputs.add(input);
    return _result;
  }
}

/// A save that keeps every result it is asked to save, or throws when told
/// to.
final class _FakeSave implements IUseCase<GameResult, Optional<Progress>> {
  _FakeSave({this.fails = false});

  final bool fails;
  final List<GameResult> saved = [];

  @override
  Future<Optional<Progress>> execute(GameResult input) async {
    if (fails) throw StateError('disk full');
    saved.add(input);
    return Optional.of(Progress());
  }
}

const _won = GameResult(300, true, Duration(seconds: 42));

void main() {
  group('SaveProgressOnMatchEndUseCase', () {
    test('should_save_the_result_when_the_action_ends_the_match', () async {
      // Rule: APP-09.
      // Arrange
      final save = _FakeSave();
      final action = SaveProgressOnMatchEndUseCase(
        _FakeAction(ActionResult.ended(_won)),
        save,
      );

      // Act
      await action.execute(7);

      // Assert
      expect(save.saved, [same(_won)]);
    });

    test(
      'should_save_nothing_when_the_action_does_not_end_the_match',
      () async {
        // Rule: APP-09.
        // Arrange
        final save = _FakeSave();
        final action = SaveProgressOnMatchEndUseCase(
          _FakeAction(const ActionResult.accepted()),
          save,
        );

        // Act
        await action.execute(7);

        // Assert
        expect(save.saved, isEmpty);
      },
    );

    test('should_return_the_inner_result_when_the_action_runs', () async {
      // Rule: APP-09.
      // Arrange
      const refused = ActionResult.rejected('play not allowed');
      final inner = _FakeAction(refused);
      final action = SaveProgressOnMatchEndUseCase(inner, _FakeSave());

      // Act
      final result = await action.execute(7);

      // Assert: the inner action ran once on the same input.
      expect(
        [result, inner.inputs],
        [
          same(refused),
          [7],
        ],
      );
    });

    test('should_pass_the_failure_on_when_the_save_fails', () async {
      // Rule: APP-09.
      // Arrange
      final action = SaveProgressOnMatchEndUseCase(
        _FakeAction(ActionResult.ended(_won)),
        _FakeSave(fails: true),
      );

      // Act
      Future<ActionResult> run() => action.execute(7);

      // Assert
      await expectLater(run, throwsStateError);
    });
  });
}
