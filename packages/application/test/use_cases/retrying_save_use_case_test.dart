import 'dart:async';

import 'package:application/i_use_case.dart';
import 'package:application/use_cases/current_progress.dart';
import 'package:application/use_cases/retrying_save_use_case.dart';
import 'package:application/use_cases/save_pending_progress_use_case.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/shared/optional.dart';
import 'package:domain/shared/progress.dart';
import 'package:test/test.dart';

import '../support/fake_logger.dart';

/// A save that keeps what it saved, fails while told to, and can be held
/// until a test lets it go.
final class _FakeSave implements IUseCase<GameResult, Progress> {
  bool fails = false;
  Completer<void>? hold;
  final List<GameResult> saved = [];

  @override
  Future<Progress> execute(GameResult input) async {
    final held = hold;
    if (held != null) await held.future;
    if (fails) throw StateError('No space left on device');
    saved.add(input);
    return Progress();
  }
}

const _first = GameResult(100, true, Duration(seconds: 1));
const _second = GameResult(200, true, Duration(seconds: 2));

bool _hasProgress(Optional<Progress> answer) =>
    answer.fold(some: (_) => true, none: () => false);

void main() {
  group('RetryingSaveUseCase', () {
    test('should_give_back_nothing_and_log_the_kind_when_a_save_fails', () async {
      // Rule: APP-09.
      // Arrange
      final save = _FakeSave()..fails = true;
      final logger = FakeLogger();
      final saves = RetryingSaveUseCase(save, logger);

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

    test('should_give_back_the_progress_when_the_save_works', () async {
      // Rule: APP-09.
      // Arrange
      final saves = RetryingSaveUseCase(_FakeSave(), FakeLogger());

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
        final saves = RetryingSaveUseCase(save, FakeLogger());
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
      final saves = RetryingSaveUseCase(save, FakeLogger());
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
      final saves = RetryingSaveUseCase(save, FakeLogger());

      // Act
      final answer = await saves.savePending();

      // Assert
      expect([_hasProgress(answer), save.saved], [false, isEmpty]);
    });

    test('should_keep_it_pending_when_the_retry_fails_again', () async {
      // Rule: APP-09.
      // Arrange
      final save = _FakeSave()..fails = true;
      final saves = RetryingSaveUseCase(save, FakeLogger());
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
        final saves = RetryingSaveUseCase(save, FakeLogger());

        // Act
        final running = saves.execute(_first);
        final retry = saves.savePending();
        final next = saves.execute(_second);
        save.hold!.complete();
        await Future.wait([running, retry, next]);

        // Assert
        expect(save.saved, [same(_first), same(_second)]);
      },
    );
  });

  group('SavePendingProgressUseCase', () {
    test('should_save_the_pending_results_when_it_runs', () async {
      // Rule: APP-09.
      // Arrange
      final save = _FakeSave()..fails = true;
      final saves = RetryingSaveUseCase(save, FakeLogger());
      await saves.execute(_first);
      save.fails = false;

      // Act
      await SavePendingProgressUseCase(saves).execute(const CurrentProgress());

      // Assert
      expect(save.saved, [same(_first)]);
    });
  });
}
