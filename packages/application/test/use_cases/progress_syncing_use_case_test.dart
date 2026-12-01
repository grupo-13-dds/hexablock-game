import 'package:application/i_use_case.dart';
import 'package:application/ports/remote_failure.dart';
import 'package:application/ports/remote_failure_kind.dart';
import 'package:application/ports/remote_result.dart';
import 'package:application/use_cases/current_progress.dart';
import 'package:application/use_cases/progress_syncing_use_case.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/progress.dart';
import 'package:test/test.dart';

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

const _play = GameResult(300, false, Duration(seconds: 42));
final _offline = RemoteResult<Progress>.failure(
  const RemoteFailure(
    RemoteFailureKind.offline,
    code: 'NETWORK_UNREACHABLE',
    message: 'no connection',
  ),
);

void main() {
  group('ProgressSyncingUseCase', () {
    test('should_sync_after_saving_when_a_play_is_saved', () async {
      // Arrange
      final calls = <String>[];
      final syncing = ProgressSyncingUseCase(
        _FakeSave(calls, Progress()),
        _FakeSync(calls, RemoteResult.success(Progress())),
      );

      // Act
      await syncing.execute(_play);

      // Assert
      expect(calls, ['save', 'sync']);
    });

    test('should_give_back_the_saved_progress_when_the_sync_fails', () async {
      // Arrange
      final saved = Progress(bests: {LevelId.none: _play});
      final syncing = ProgressSyncingUseCase(
        _FakeSave([], saved),
        _FakeSync([], _offline),
      );

      // Act
      final progress = await syncing.execute(_play);

      // Assert
      expect(progress, same(saved));
    });
  });
}
