import 'dart:async';

import 'package:application/i_use_case.dart';
import 'package:application/ports/remote_failure.dart';
import 'package:application/ports/remote_failure_kind.dart';
import 'package:application/ports/remote_result.dart';
import 'package:application/use_cases/current_progress.dart';
import 'package:application/use_cases/decorators/sync_progress_after_save_use_case.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/progress.dart';
import 'package:test/test.dart';

import '../../support/fake_logger.dart';

/// A save that records the order it ran in and gives back a fixed progress.
final class _FakeSave implements IUseCase<GameResult, Progress> {
  _FakeSave(this._calls, this._answer);

  final List<String> _calls;
  final Progress _answer;

  @override
  Future<Progress> execute(GameResult input) async {
    _calls.add('save');
    return _answer;
  }
}

/// A sync that records the order it ran in and answers [_answer].
final class _FakeSync
    implements IUseCase<CurrentProgress, RemoteResult<Progress>> {
  _FakeSync(this._calls, this._answer);

  final List<String> _calls;
  final RemoteResult<Progress> _answer;

  @override
  Future<RemoteResult<Progress>> execute(CurrentProgress input) async {
    _calls.add('sync');
    return _answer;
  }
}

/// A sync that does not answer until the test lets it, and keeps going
/// after the caller moved on.
final class _FakeSlowSync
    implements IUseCase<CurrentProgress, RemoteResult<Progress>> {
  final Completer<RemoteResult<Progress>> _answer = Completer();

  /// How many times the sync started.
  int started = 0;

  /// Makes the sync fail with [error], as a corrupt file would.
  void failWith(Object error) => _answer.completeError(error);

  @override
  Future<RemoteResult<Progress>> execute(CurrentProgress input) {
    started++;
    return _answer.future;
  }
}

const _play = GameResult(300, false, Duration(seconds: 42));
final _offline = RemoteResult<Progress>.failure(
  const RemoteFailure(
    RemoteFailureKind.offline,
    code: 'NETWORK_UNREACHABLE',
    message: 'no connection',
  ),
);

void main() {
  group('SyncProgressAfterSaveUseCase', () {
    test('should_sync_after_saving_when_a_play_is_saved', () async {
      // Rule: API-02.
      // Arrange
      final calls = <String>[];
      final syncing = SyncProgressAfterSaveUseCase(
        _FakeSave(calls, Progress()),
        _FakeSync(calls, RemoteResult.success(Progress())),
        FakeLogger(),
      );

      // Act
      await syncing.execute(_play);

      // Assert
      expect(calls, ['save', 'sync']);
    });

    test('should_give_back_the_saved_progress_when_the_sync_fails', () async {
      // Rule: API-02.
      // Arrange
      final saved = Progress(bests: {LevelId.none: _play});
      final syncing = SyncProgressAfterSaveUseCase(
        _FakeSave([], saved),
        _FakeSync([], _offline),
        FakeLogger(),
      );

      // Act
      final progress = await syncing.execute(_play);

      // Assert
      expect(progress, same(saved));
    });

    test(
      'should_give_back_the_saved_progress_when_the_sync_is_still_out',
      () async {
        // Rule: API-02.
        // Arrange
        final saved = Progress(bests: {LevelId.none: _play});
        final sync = _FakeSlowSync();
        final syncing = SyncProgressAfterSaveUseCase(
          _FakeSave([], saved),
          sync,
          FakeLogger(),
        );

        // Act
        final progress = await syncing.execute(_play);

        // Assert
        expect(progress, same(saved));
        expect(sync.started, 1);
      },
    );

    test('should_log_and_not_throw_when_the_sync_throws', () async {
      // Rule: API-02.
      // Arrange
      final logger = FakeLogger();
      final uncaught = <Object>[];

      // Act
      // The fake and the use case are built inside the guarded zone, so an
      // error nobody handled lands in `uncaught`.
      await runZonedGuarded(() async {
        final sync = _FakeSlowSync();
        final syncing = SyncProgressAfterSaveUseCase(
          _FakeSave([], Progress()),
          sync,
          logger,
        );
        await syncing.execute(_play);
        sync.failWith(const FormatException('corrupt progress'));
        await Future<void>.delayed(Duration.zero);
      }, (error, _) => uncaught.add(error));

      // Assert
      expect(uncaught, isEmpty);
      expect(logger.messages, hasLength(1));
    });
  });
}
