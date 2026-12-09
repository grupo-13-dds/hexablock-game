import 'package:adapters/repositories/stored_user_context.dart';
import 'package:application/ports/access_token.dart';
import 'package:application/ports/i_player_name_store.dart';
import 'package:application/ports/i_token_store.dart';
import 'package:application/ports/signed_in_player.dart';
import 'package:domain/shared/optional.dart';
import 'package:test/test.dart';

final _older = AccessToken('older-token', DateTime.utc(2026, 11, 21));
final _newer = AccessToken('newer-token', DateTime.utc(2026, 11, 22));
final _ana = SignedInPlayer(
  playerId: 'player-1',
  username: 'ana',
  token: _newer,
);

/// A name store kept in memory.
final class _FakeNameStore implements IPlayerNameStore {
  String kept = 'none';

  @override
  Future<Optional<String>> read() async => Optional.of(kept);

  @override
  Future<void> keep(String username) async => kept = username;

  @override
  Future<void> clear() async => kept = 'none';
}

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

/// A token store kept in memory that starts with [_token] kept.
final class _FakeTokenStore implements ITokenStore {
  _FakeTokenStore(AccessToken token) : _token = Optional.of(token);

  Optional<AccessToken> _token;

  /// The value of the token kept, or `none` when none is.
  String get keptValue =>
      _token.fold(some: (token) => token.value, none: () => 'none');

  @override
  Future<Optional<AccessToken>> read() async => _token;

  @override
  Future<void> keep(AccessToken token) async => _token = Optional.of(token);

  @override
  Future<void> clear() async => _token = const Optional.none();

  @override
  Future<void> forgetIfKept(AccessToken token) async => clear();
}

void main() {
  group('StoredUserContext', () {
    test('should_keep_the_token_and_the_name_when_a_player_signs_in', () async {
      // Rule: API-01.
      // Arrange
      final tokens = _FakeTokenStore(_older);
      final names = _FakeNameStore();
      final context = StoredUserContext(tokens, names);

      // Act
      await context.keep(_ana);

      // Assert
      expect([tokens.keptValue, names.kept], [_newer.value, 'ana']);
    });

    test('should_bring_the_old_token_back_when_the_name_fails', () async {
      // Rule: API-01.
      // Arrange
      final tokens = _FakeTokenStore(_older);
      final context = StoredUserContext(tokens, _FakeNameStoreThatFails());

      // Act
      final keeping = context.keep(_ana);

      // Assert
      await expectLater(keeping, throwsStateError);
      expect(tokens.keptValue, _older.value);
    });

    test(
      'should_throw_the_restore_failure_when_the_old_token_cannot_come_back',
      () async {
        // Rule: API-01.
        // Arrange
        final context = StoredUserContext(
          _FakeTokenStoreThatBreaksAfterOneKeep(_older),
          _FakeNameStoreThatFails(),
        );

        // Act
        final keeping = context.keep(_ana);

        // Assert: the token state is the worse problem, so its failure is
        // the one that goes on, for the LoggedUseCase around the sign-in.
        await expectLater(
          keeping,
          throwsA(
            isA<StateError>().having(
              (error) => error.message,
              'message',
              'the old token cannot come back',
            ),
          ),
        );
      },
    );
  });
}
