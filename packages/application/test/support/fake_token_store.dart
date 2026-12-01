import 'package:application/ports/access_token.dart';
import 'package:application/ports/i_token_store.dart';

/// A token store kept in memory, for tests.
final class FakeTokenStore implements ITokenStore {
  /// Creates a store where nobody signed in.
  FakeTokenStore() : _token = AccessToken.none;

  /// Creates a store that starts with [token] kept.
  FakeTokenStore.keeping(AccessToken token) : _token = token;

  AccessToken _token;

  @override
  Future<AccessToken> read() async => _token;

  @override
  Future<void> keep(AccessToken token) async => _token = token;

  @override
  Future<void> clear() async => _token = AccessToken.none;
}
