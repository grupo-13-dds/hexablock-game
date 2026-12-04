import 'dart:async';

import 'package:application/ports/access_token.dart';
import 'package:application/ports/i_progress_repository.dart';
import 'package:application/ports/remote_failure.dart';
import 'package:application/ports/remote_failure_kind.dart';
import 'package:application/ports/remote_result.dart';
import 'package:application/use_cases/current_progress_request.dart';
import 'package:application/use_cases/save_progress_use_case.dart';
import 'package:application/use_cases/sync_progress_use_case.dart';
import 'package:domain/engine/game_result.dart';
import 'package:domain/engine/level_id.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/high_score_progress.dart';
import 'package:domain/shared/level_stars_progress.dart';
import 'package:domain/shared/progress.dart';
import 'package:test/test.dart';

import '../support/fake_progress_repository.dart';
import '../support/fake_progress_sync_gateway.dart';
import '../support/fake_token_store.dart';

const _lines = GameId('lines');
const _fit = GameId('fit');
final _token = AccessToken('token-for-player-1', DateTime.utc(2026, 11, 21));
const _offline = RemoteFailure(
  RemoteFailureKind.offline,
  code: 'NETWORK_UNREACHABLE',
  message: 'no connection',
);
const _expired = RemoteFailure(
  RemoteFailureKind.unauthenticated,
  code: 'NOT_AUTHENTICATED',
  message: 'This action needs a session.',
);

/// A progress store whose load can be held: the load hands back what the
/// store held when it was asked, however long it waits, as a slow disk
/// would.
final class _FakeSlowLoadRepository implements IProgressRepository {
  final FakeProgressRepository _inner = FakeProgressRepository();

  /// What a load waits for before answering.
  Future<void> Function() beforeAnswering = () async {};

  @override
  Future<Progress> load(GameId gameId) async {
    final snapshot = await _inner.load(gameId);
    await beforeAnswering();
    return snapshot;
  }

  @override
  Future<void> save(GameId gameId, Progress progress) =>
      _inner.save(gameId, progress);

  @override
  Future<Progress> update(
    GameId gameId,
    Progress Function(Progress saved) change,
  ) => _inner.update(gameId, change);
}

void main() {
  group('SyncProgressUseCase', () {
    late FakeProgressRepository repository;
    late FakeProgressSyncGateway gateway;

    setUp(() {
      repository = FakeProgressRepository();
      gateway = FakeProgressSyncGateway(RemoteResult.success([]));
    });

    SyncProgressUseCase linesSync(FakeTokenStore tokens) => SyncProgressUseCase(
      repository,
      tokens,
      gateway,
      _lines,
      const HighScoreProgress(),
    );

    test('should_fail_without_calling_when_nobody_signed_in', () async {
      // Rule: API-02.
      // Arrange
      final sync = linesSync(FakeTokenStore());

      // Act
      final result = await sync.execute(const CurrentProgressRequest());

      // Assert
      expect(
        result.fold(onSuccess: (_) => '', onFailure: (failure) => failure.code),
        'NOT_SIGNED_IN',
      );
      expect(gateway.sent, isEmpty);
    });

    test('should_send_every_saved_best_when_a_player_signed_in', () async {
      // Rule: API-02.
      // Arrange: a Fit progress with two levels played.
      final first = GameResult(
        3,
        true,
        Duration(seconds: 20),
        levelId: LevelId('fit-01'),
      );
      final second = GameResult(
        2,
        true,
        Duration(seconds: 50),
        levelId: LevelId('fit-02'),
      );
      await repository.save(
        _fit,
        Progress(bests: {first.levelId: first, second.levelId: second}),
      );
      final sync = SyncProgressUseCase(
        repository,
        FakeTokenStore.keeping(_token),
        gateway,
        _fit,
        const LevelStarsProgress(),
      );

      // Act
      await sync.execute(const CurrentProgressRequest());

      // Assert
      expect(gateway.sent.single, unorderedEquals([first, second]));
      expect(gateway.tokens.single, _token);
    });

    test('should_keep_the_server_best_when_it_beats_the_saved_one', () async {
      // Rule: LIN-12.
      // Arrange: 100 saved here, 900 played on another device.
      await repository.save(
        _lines,
        Progress(
          bests: {LevelId.none: const GameResult(100, false, Duration.zero)},
        ),
      );
      gateway.answer = RemoteResult.success([
        const GameResult(900, false, Duration.zero),
      ]);
      final sync = linesSync(FakeTokenStore.keeping(_token));

      // Act
      await sync.execute(const CurrentProgressRequest());

      // Assert
      expect((await repository.load(_lines)).scoreFor(LevelId.none), 900);
    });

    test(
      'should_keep_a_match_saved_during_the_call_when_the_server_answers',
      () async {
        // Rule: LIN-12.
        // Arrange: 100 saved before the call, 500 saved while it is out.
        await repository.save(
          _lines,
          Progress(
            bests: {LevelId.none: const GameResult(100, false, Duration.zero)},
          ),
        );
        gateway.onSync = () => repository.save(
          _lines,
          Progress(
            bests: {LevelId.none: const GameResult(500, false, Duration.zero)},
          ),
        );
        gateway.answer = RemoteResult.success([
          const GameResult(300, false, Duration.zero),
        ]);
        final sync = linesSync(FakeTokenStore.keeping(_token));

        // Act
        await sync.execute(const CurrentProgressRequest());

        // Assert
        expect((await repository.load(_lines)).scoreFor(LevelId.none), 500);
      },
    );

    test('should_save_nothing_when_the_server_best_is_not_better', () async {
      // Rule: LIN-12.
      // Arrange
      await repository.save(
        _lines,
        Progress(
          bests: {LevelId.none: const GameResult(900, false, Duration.zero)},
        ),
      );
      final savesBefore = repository.saves;
      gateway.answer = RemoteResult.success([
        const GameResult(700, false, Duration.zero),
      ]);
      final sync = linesSync(FakeTokenStore.keeping(_token));

      // Act
      final result = await sync.execute(const CurrentProgressRequest());

      // Assert
      expect(repository.saves, savesBefore);
      expect(
        result.fold(
          onSuccess: (progress) => progress.scoreFor(LevelId.none),
          onFailure: (_) => -1,
        ),
        900,
      );
    });

    test(
      'should_keep_a_best_saved_meanwhile_when_the_merge_overlaps_a_save',
      () async {
        // Rule: API-02.
        // Arrange: Fit level 1 is saved here and the server holds a better
        // one; the progress load of the merge is held while level 2 is saved.
        final levelOne = LevelId('fit-01');
        final levelTwo = LevelId('fit-02');
        final slow = _FakeSlowLoadRepository();
        await slow.save(
          _fit,
          Progress(
            bests: {
              levelOne: GameResult(
                1,
                true,
                const Duration(seconds: 90),
                levelId: levelOne,
              ),
            },
          ),
        );
        final release = Completer<void>();
        gateway.onSync = () async {
          slow.beforeAnswering = () {
            slow.beforeAnswering = () async {};
            return release.future;
          };
        };
        gateway.answer = RemoteResult.success([
          GameResult(3, true, const Duration(seconds: 20), levelId: levelOne),
        ]);
        final sync = SyncProgressUseCase(
          slow,
          FakeTokenStore.keeping(_token),
          gateway,
          _fit,
          const LevelStarsProgress(),
        );

        // Act
        final syncing = sync.execute(const CurrentProgressRequest());
        await pumpEventQueue();
        await SaveProgressUseCase(
          slow,
          _fit,
          const LevelStarsProgress(),
        ).execute(
          GameResult(2, true, const Duration(seconds: 50), levelId: levelTwo),
        );
        release.complete();
        await syncing;

        // Assert
        final progress = await slow.load(_fit);
        expect(progress.scoreFor(levelTwo), 2);
        expect(progress.scoreFor(levelOne), 3);
      },
    );

    test('should_keep_the_local_progress_when_the_device_is_offline', () async {
      // Rule: API-02.
      // Arrange
      await repository.save(
        _lines,
        Progress(
          bests: {LevelId.none: const GameResult(100, false, Duration.zero)},
        ),
      );
      gateway.answer = RemoteResult.failure(_offline);
      final tokens = FakeTokenStore.keeping(_token);
      final sync = linesSync(tokens);

      // Act
      final result = await sync.execute(const CurrentProgressRequest());

      // Assert
      expect(
        result.fold(
          onSuccess: (_) => 'synced',
          onFailure: (failure) => failure.kind.name,
        ),
        RemoteFailureKind.offline.name,
      );
      expect((await repository.load(_lines)).scoreFor(LevelId.none), 100);
      expect(await tokens.keptValue(), _token.value);
    });

    test('should_forget_the_token_when_the_server_refuses_it', () async {
      // Rule: API-02.
      // Arrange
      gateway.answer = RemoteResult.failure(_expired);
      final tokens = FakeTokenStore.keeping(_token);
      final sync = linesSync(tokens);

      // Act
      await sync.execute(const CurrentProgressRequest());

      // Assert
      expect(await tokens.keptValue(), 'none');
    });

    test('should_keep_the_newer_token_when_an_older_one_is_refused', () async {
      // Rule: API-02.
      // Arrange
      final tokens = FakeTokenStore.keeping(_token);
      final newer = AccessToken(
        'token-after-signing-in-again',
        _token.expiresAt,
      );
      gateway.onSync = () => tokens.keep(newer);
      gateway.answer = RemoteResult.failure(_expired);
      final sync = linesSync(tokens);

      // Act
      await sync.execute(const CurrentProgressRequest());

      // Assert
      expect(await tokens.keptValue(), newer.value);
    });
  });
}
