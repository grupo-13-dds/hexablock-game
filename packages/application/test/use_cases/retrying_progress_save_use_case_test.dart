import 'dart:async';

import 'package:application/i_use_case.dart';
import 'package:application/use_cases/current_progress.dart';
import 'package:application/use_cases/retrying_progress_save_use_case.dart';
import 'package:application/use_cases/save_pending_progress_use_case.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/shared/optional.dart';
import 'package:domain/shared/progress.dart';
import 'package:test/test.dart';

import '../support/fake_logger.dart';

/// A disk that has no room left: a failure that can pass.
final class _FakeDiskFull implements Exception {
  const _FakeDiskFull();
}

/// A save that keeps what it saved, fails while told to (always, or only
/// for one result), and can be held until a test lets it go.
final class _FakeSave implements IUseCase<GameResult, Progress> {
  bool fails = false;
  GameResult failsFor = const GameResult(-1, false, Duration.zero);
  Completer<void> hold = Completer<void>()..complete();
  final List<GameResult> saved = [];

  @override
  Future<Progress> execute(GameResult input) async {
    await hold.future;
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

/// A save with a bug on its first call only.
final class _FakeBuggyOnce implements IUseCase<GameResult, Progress> {
  bool _calledOnce = false;
  final List<GameResult> saved = [];

  @override
  Future<Progress> execute(GameResult input) async {
    if (!_calledOnce) {
      _calledOnce = true;
      throw StateError('a bug');
    }
    saved.add(input);
    return Progress();
  }
}

const _first = GameResult(100, true, Duration(seconds: 1));
const _second = GameResult(200, true, Duration(seconds: 2));

bool _hasProgress(Optional<Progress> answer) =>
    answer.fold(some: (_) => true, none: () => false);

void main() {
  group('RetryingProgressSaveUseCase', () {
    test('should_give_back_nothing_and_log_the_kind_when_a_save_fails', () async {
      // Rule: APP-09.
      // Arrange
      final save = _FakeSave()..fails = true;
      final logger = FakeLogger();
      final saves = RetryingProgressSaveUseCase(save, logger);

      // Act
      final answer = await saves.execute(_first);

      // Assert
      expect(
        [_hasProgress(answer), logger.messages],
        [
          false,
          [
            'The progress could not be saved yet, it will be retried: _FakeDiskFull',
          ],
        ],
      );
    });

    test('should_give_back_the_progress_when_the_save_works', () async {
      // Rule: APP-09.
      // Arrange
      final saves = RetryingProgressSaveUseCase(_FakeSave(), FakeLogger());

      // Act
      final answer = await saves.execute(_first);

      // Assert
      expect(_hasProgress(answer), isTrue);
    });

    test(
      'should_save_the_pending_result_first_when_the_next_one_arrives',
      () async {
        // Rule: APP-09.
        // Arrange
        final save = _FakeSave()..fails = true;
        final saves = RetryingProgressSaveUseCase(save, FakeLogger());
        await saves.execute(_first);
        save.fails = false;

        // Act
        await saves.execute(_second);

        // Assert
        expect(save.saved, [same(_first), same(_second)]);
      },
    );

    test('should_save_what_is_pending_when_savePending_runs', () async {
      // Rule: APP-09.
      // Arrange
      final save = _FakeSave()..fails = true;
      final saves = RetryingProgressSaveUseCase(save, FakeLogger());
      await saves.execute(_first);
      save.fails = false;

      // Act
      final answer = await saves.savePending();

      // Assert
      expect(
        [_hasProgress(answer), save.saved],
        [
          true,
          [same(_first)],
        ],
      );
    });

    test('should_save_nothing_when_nothing_is_pending', () async {
      // Rule: APP-09.
      // Arrange
      final save = _FakeSave();
      final saves = RetryingProgressSaveUseCase(save, FakeLogger());

      // Act
      final answer = await saves.savePending();

      // Assert
      expect([_hasProgress(answer), save.saved], [false, isEmpty]);
    });

    test('should_keep_it_pending_when_the_retry_fails_again', () async {
      // Rule: APP-09.
      // Arrange
      final save = _FakeSave()..fails = true;
      final saves = RetryingProgressSaveUseCase(save, FakeLogger());
      await saves.execute(_first);
      await saves.savePending();
      save.fails = false;

      // Act
      await saves.savePending();

      // Assert
      expect(save.saved, [same(_first)]);
    });

    test(
      'should_save_each_result_once_when_a_retry_runs_during_a_save',
      () async {
        // Rule: APP-09.
        // Arrange
        final save = _FakeSave()..hold = Completer<void>();
        final saves = RetryingProgressSaveUseCase(save, FakeLogger());

        // Act
        final running = saves.execute(_first);
        final retry = saves.savePending();
        final next = saves.execute(_second);
        save.hold.complete();
        await Future.wait([running, retry, next]);

        // Assert
        expect(save.saved, [same(_first), same(_second)]);
      },
    );
  });

  group('RetryingProgressSaveUseCase, a failure that lasts', () {
    test(
      'should_save_the_next_result_when_an_earlier_one_keeps_failing',
      () async {
        // Rule: APP-09.
        // Arrange
        final save = _FakeSave()..failsFor = _first;
        final saves = RetryingProgressSaveUseCase(save, FakeLogger());
        await saves.execute(_first);

        // Act
        final answer = await saves.execute(_second);

        // Assert
        expect(
          [save.saved, _hasProgress(answer)],
          [
            [same(_second)],
            true,
          ],
        );
      },
    );

    test('should_give_a_result_up_when_it_failed_the_most_attempts', () async {
      // Rule: APP-09.
      // Arrange
      final save = _FakeSave()..fails = true;
      final logger = FakeLogger();
      final saves = RetryingProgressSaveUseCase(save, logger);
      await saves.execute(_first);

      // Act
      for (var i = 1; i < RetryingProgressSaveUseCase.maxAttempts; i++) {
        await saves.savePending();
      }
      save.fails = false;
      await saves.savePending();

      // Assert
      expect(
        [save.saved, logger.messages.last],
        [
          isEmpty,
          'A best was given up after ${RetryingProgressSaveUseCase.maxAttempts} '
              'failed saves: _FakeDiskFull',
        ],
      );
    });

    test('should_retry_and_log_a_bug_like_any_failed_save', () async {
      // Rule: APP-09.
      // Arrange
      final logger = FakeLogger();
      final saves = RetryingProgressSaveUseCase(_FakeBuggySave(), logger);

      // Act
      final answer = await saves.execute(_first);

      // Assert
      expect(
        [_hasProgress(answer), logger.messages],
        [
          false,
          [
            'The progress could not be saved yet, it will be retried: StateError',
          ],
        ],
      );
    });

    test('should_save_both_results_when_a_save_had_a_bug_once', () async {
      // Rule: APP-09.
      // Arrange
      final buggy = _FakeBuggyOnce();
      final saves = RetryingProgressSaveUseCase(buggy, FakeLogger());
      await saves.execute(_first);

      // Act
      final answer = await saves.execute(_second);

      // Assert
      expect(
        [buggy.saved, _hasProgress(answer)],
        [
          [same(_first), same(_second)],
          true,
        ],
      );
    });

    test(
      'should_give_back_the_progress_saved_when_a_later_result_fails',
      () async {
        // Rule: APP-09.
        // Arrange
        final save = _FakeSave()..fails = true;
        final saves = RetryingProgressSaveUseCase(save, FakeLogger());
        await saves.execute(_first);
        save
          ..fails = false
          ..failsFor = _second;

        // Act
        final answer = await saves.execute(_second);

        // Assert
        expect(
          [save.saved, _hasProgress(answer)],
          [
            [same(_first)],
            true,
          ],
        );
      },
    );
  });

  group('SavePendingProgressUseCase', () {
    test('should_save_the_pending_results_when_it_runs', () async {
      // Rule: APP-09.
      // Arrange
      final save = _FakeSave()..fails = true;
      final saves = RetryingProgressSaveUseCase(save, FakeLogger());
      await saves.execute(_first);
      save.fails = false;

      // Act
      await SavePendingProgressUseCase(saves).execute(const CurrentProgress());

      // Assert
      expect(save.saved, [same(_first)]);
    });
  });
}
