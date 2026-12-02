import 'package:application/i_use_case.dart';
import 'package:application/ports/access_token.dart';
import 'package:application/ports/remote_failure.dart';
import 'package:application/ports/remote_failure_kind.dart';
import 'package:application/ports/remote_result.dart';
import 'package:application/ports/signed_in_player.dart';
import 'package:application/use_cases/current_progress.dart';
import 'package:application/use_cases/log_in_request.dart';
import 'package:application/use_cases/decorators/sync_progress_after_sign_in_use_case.dart';
import 'package:domain/shared/progress.dart';
import 'package:test/test.dart';

import '../../support/fake_logger.dart';

/// A sign-in that records that it ran and answers [_answer].
final class _FakeSignIn
    implements IUseCase<LogInRequest, RemoteResult<SignedInPlayer>> {
  _FakeSignIn(this._calls, this._answer);

  final List<String> _calls;
  final RemoteResult<SignedInPlayer> _answer;

  @override
  Future<RemoteResult<SignedInPlayer>> execute(LogInRequest input) async {
    _calls.add('sign in');
    return _answer;
  }
}

/// A sync that records [_name] when it runs and then throws [_error].
final class _FakeThrowingSync
    implements IUseCase<CurrentProgress, RemoteResult<Progress>> {
  _FakeThrowingSync(this._calls, this._name, this._error);

  final List<String> _calls;
  final String _name;
  final Object _error;

  @override
  Future<RemoteResult<Progress>> execute(CurrentProgress input) async {
    _calls.add(_name);
    throw _error;
  }
}

/// A sync that records [_name] when it runs and answers [_answer].
final class _FakeSync
    implements IUseCase<CurrentProgress, RemoteResult<Progress>> {
  _FakeSync(this._calls, this._name, this._answer);

  final List<String> _calls;
  final String _name;
  final RemoteResult<Progress> _answer;

  @override
  Future<RemoteResult<Progress>> execute(CurrentProgress input) async {
    _calls.add(_name);
    return _answer;
  }
}

final _ana = SignedInPlayer(
  playerId: 'player-1',
  username: 'ana',
  token: AccessToken('token-for-player-1', DateTime.utc(2026, 12, 4)),
);
const _login = LogInRequest(email: 'ana@example.com', password: 'secret-123');
RemoteResult<TValue> _offline<TValue>() => RemoteResult<TValue>.failure(
  const RemoteFailure(
    RemoteFailureKind.offline,
    code: 'NETWORK_UNREACHABLE',
    message: 'no connection',
  ),
);

void main() {
  group('SyncProgressAfterSignInUseCase', () {
    test('should_sync_every_game_when_the_sign_in_succeeds', () async {
      // Rule: API-01, API-02.
      // Arrange
      final calls = <String>[];
      final signIn = SyncProgressAfterSignInUseCase(
        _FakeSignIn(calls, RemoteResult.success(_ana)),
        [
          _FakeSync(calls, 'lines', RemoteResult.success(Progress())),
          _FakeSync(calls, 'fit', RemoteResult.success(Progress())),
        ],
        FakeLogger(),
      );

      // Act
      await signIn.execute(_login);

      // Assert
      expect(calls, ['sign in', 'lines', 'fit']);
    });

    test('should_sync_nothing_when_the_sign_in_fails', () async {
      // Rule: API-01.
      // Arrange
      final calls = <String>[];
      final signIn = SyncProgressAfterSignInUseCase(
        _FakeSignIn(calls, _offline()),
        [_FakeSync(calls, 'lines', RemoteResult.success(Progress()))],
        FakeLogger(),
      );

      // Act
      await signIn.execute(_login);

      // Assert
      expect(calls, ['sign in']);
    });

    test('should_give_back_the_player_when_a_sync_fails', () async {
      // Rule: API-01, API-02.
      // Arrange
      final signIn = SyncProgressAfterSignInUseCase(
        _FakeSignIn([], RemoteResult.success(_ana)),
        [_FakeSync([], 'lines', _offline())],
        FakeLogger(),
      );

      // Act
      final result = await signIn.execute(_login);

      // Assert
      expect(
        result.fold(
          onSuccess: (player) => player.username,
          onFailure: (_) => '',
        ),
        'ana',
      );
    });

    test('should_give_back_the_player_when_a_sync_throws', () async {
      // Rule: API-01, API-02.
      // Arrange
      final calls = <String>[];
      final logger = FakeLogger();
      final signIn = SyncProgressAfterSignInUseCase(
        _FakeSignIn(calls, RemoteResult.success(_ana)),
        [
          _FakeThrowingSync(calls, 'lines', const FormatException('corrupt')),
          _FakeSync(calls, 'fit', RemoteResult.success(Progress())),
        ],
        logger,
      );

      // Act
      final result = await signIn.execute(_login);

      // Assert
      expect(
        result.fold(
          onSuccess: (player) => player.username,
          onFailure: (_) => '',
        ),
        'ana',
      );
      expect(calls, ['sign in', 'lines', 'fit']);
      expect(logger.messages, hasLength(1));
    });
  });
}
