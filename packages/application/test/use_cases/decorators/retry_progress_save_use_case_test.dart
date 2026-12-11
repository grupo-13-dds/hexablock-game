import 'package:application/i_use_case.dart';
import 'package:application/use_cases/current_progress_request.dart';
import 'package:application/use_cases/decorators/retry_progress_save_use_case.dart';
import 'package:application/use_cases/save_pending_progress_use_case.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/shared/optional.dart';
import 'package:domain/shared/progress.dart';
import 'package:test/test.dart';

import '../../support/fake_pending_saves.dart';

/// A disk that has no room left: a failure that can pass.
final class _FakeDiskFull implements Exception {
  const _FakeDiskFull();
}

/// A save that keeps what it saved and fails while told to (always, or
/// only for one result).
final class _FakeSave implements IUseCase<GameResult, Progress> {
  bool fails = false;
  GameResult failsFor = const GameResult(-1, false, Duration.zero);
  final List<GameResult> saved = [];

  @override
  Future<Progress> execute(GameResult input) async {
    if (fails || identical(input, failsFor)) throw const _FakeDiskFull();
    saved.add(input);
    return Progress();
  }
}

/// A save with a bug: it throws an `Error`, which is not a failure to retry.
final class _FakeBuggySave implements IUseCase<GameResult, Progress> {
  @override
  Future<Progress> execute(GameResult input) async => throw StateError('a bug');
}

const _first = GameResult(100, true, Duration(seconds: 1));
const _second = GameResult(200, true, Duration(seconds: 2));

bool _hasProgress(Optional<Progress> answer) =>
    answer.fold(some: (_) => true, none: () => false);

Future<Optional<Progress>> _retry(FakePendingSaves pending, _FakeSave save) =>
    SavePendingProgressUseCase(
      pending,
      save,
    ).execute(const CurrentProgressRequest());

void main() {
  group('RetryProgressSaveUseCase', () {
    test(
      'should_give_back_nothing_and_keep_it_pending_when_a_save_fails',
      () async {
        // Rule: APP-09.
        // Arrange
        final pending = FakePendingSaves();
        final saves = RetryProgressSaveUseCase(
          _FakeSave()..fails = true,
          pending,
        );

        // Act
        final answer = await saves.execute(_first);

        // Assert
        expect(
          [_hasProgress(answer), pending.results],
          [
            false,
            [same(_first)],
          ],
        );
      },
    );

    test('should_give_back_the_progress_when_the_save_works', () async {
      // Rule: APP-09.
      // Arrange
      final pending = FakePendingSaves();
      final saves = RetryProgressSaveUseCase(_FakeSave(), pending);

      // Act
      final answer = await saves.execute(_first);

      // Assert
      expect([_hasProgress(answer), pending.hasPending], [true, false]);
    });

    test('should_keep_the_best_pending_when_the_save_has_a_bug', () async {
      // Rule: APP-09.
      // Arrange
      final pending = FakePendingSaves();
      final saves = RetryProgressSaveUseCase(_FakeBuggySave(), pending);

      // Act
      final answer = await saves.execute(_first);

      // Assert
      expect([_hasProgress(answer), pending.hasPending], [false, true]);
    });
  });

  group('SavePendingProgressUseCase', () {
    test('should_save_what_is_pending_when_it_runs', () async {
      // Rule: APP-09.
      // Arrange
      final pending = FakePendingSaves();
      await pending.add(_first);
      final save = _FakeSave();

      // Act
      final answer = await _retry(pending, save);

      // Assert
      expect(
        [_hasProgress(answer), save.saved, pending.hasPending],
        [
          true,
          [same(_first)],
          false,
        ],
      );
    });

    test('should_save_nothing_when_nothing_is_pending', () async {
      // Rule: APP-09.
      // Arrange
      final save = _FakeSave();

      // Act
      final answer = await _retry(FakePendingSaves(), save);

      // Assert
      expect([_hasProgress(answer), save.saved], [false, isEmpty]);
    });

    test('should_keep_it_pending_when_the_retry_fails_again', () async {
      // Rule: APP-09.
      // Arrange
      final pending = FakePendingSaves();
      await pending.add(_first);
      final save = _FakeSave()..fails = true;
      await _retry(pending, save);
      save.fails = false;

      // Act
      await _retry(pending, save);

      // Assert
      expect(save.saved, [same(_first)]);
    });

    test(
      'should_save_the_next_result_when_an_earlier_one_keeps_failing',
      () async {
        // Rule: APP-09.
        // Arrange
        final pending = FakePendingSaves();
        await pending.add(_first);
        await pending.add(_second);
        final save = _FakeSave()..failsFor = _first;

        // Act
        final answer = await _retry(pending, save);

        // Assert
        expect(
          [save.saved, pending.results, _hasProgress(answer)],
          [
            [same(_second)],
            [same(_first)],
            true,
          ],
        );
      },
    );

    test(
      'should_give_a_result_up_and_throw_when_it_failed_the_most_retries',
      () async {
        // Rule: APP-09.
        // Arrange: retries up to one short of the limit.
        final pending = FakePendingSaves();
        await pending.add(_first);
        final save = _FakeSave()..fails = true;
        for (var i = 1; i < SavePendingProgressUseCase.maxAttempts; i++) {
          await _retry(pending, save);
        }

        // Act
        final lastTry = _retry(pending, save);

        // Assert: the give-up is thrown for the LoggedUseCase around the
        // pending save, and the result is no longer kept.
        await expectLater(lastTry, throwsStateError);
        expect(pending.hasPending, isFalse);
      },
    );
  });
}
