import 'package:application/ports/access_token.dart';
import 'package:application/ports/i_player_name_store.dart';
import 'package:application/ports/i_token_store.dart';
import 'package:application/ports/signed_in_player.dart';
import 'package:application/use_cases/sign_in_keeper.dart';
import 'package:domain/shared/optional.dart';
import 'package:test/test.dart';

import '../support/fake_logger.dart';

import '../support/fake_token_store.dart';

final _older = AccessToken('older-token', DateTime.utc(2026, 11, 21));
final _newer = AccessToken('newer-token', DateTime.utc(2026, 11, 22));
final _ana = SignedInPlayer(
  playerId: 'player-1',
  username: 'ana',
  token: _newer,
);

/// A name store that cannot keep a name.
final class _FakeNameStoreThatFails implements IPlayerNameStore {
  @override
  Future<Optional<String>> read() async => const Optional.none();

  @override
  Future<void> keep(String username) async =>
      throw StateError('the name cannot be kept');

  @override
  Future<void> clear() async {}
}

/// A token store that keeps one token, then fails every later write, as a
/// disk that fills up would.
final class _FakeTokenStoreThatBreaksAfterOneKeep implements ITokenStore {
  _FakeTokenStoreThatBreaksAfterOneKeep(this._token);

  final AccessToken _token;
  bool _kept = false;

  @override
  Future<Optional<AccessToken>> read() async => Optional.of(_token);

  @override
  Future<void> keep(AccessToken token) async {
    if (_kept) throw StateError('the old token cannot come back');
    _kept = true;
  }

  @override
  Future<void> clear() async => throw StateError('cannot clear');

  @override
  Future<void> forgetIfKept(AccessToken token) async =>
      throw StateError('cannot forget');
}

void main() {
  group('SignInKeeper', () {
    test('should_bring_the_old_token_back_when_the_name_fails', () async {
      // Rule: API-01.
      // Arrange
      final tokens = FakeTokenStore.keeping(_older);
      final keeper = SignInKeeper(
        tokens,
        _FakeNameStoreThatFails(),
        FakeLogger(),
      );

      // Act
      final keeping = keeper.keep(_ana);

      // Assert
      await expectLater(keeping, throwsStateError);
      expect(await tokens.keptValue(), _older.value);
    });

    test(
      'should_rethrow_the_name_failure_when_the_old_token_cannot_come_back',
      () async {
        // Rule: API-01.
        // Arrange
        final logger = FakeLogger();
        final keeper = SignInKeeper(
          _FakeTokenStoreThatBreaksAfterOneKeep(_older),
          _FakeNameStoreThatFails(),
          logger,
        );

        // Act
        final keeping = keeper.keep(_ana);

        // Assert
        await expectLater(
          keeping,
          throwsA(
            isA<StateError>().having(
              (error) => error.message,
              'message',
              'the name cannot be kept',
            ),
          ),
        );
        expect(logger.messages.single, contains('could not come back'));
      },
    );
  });
}
