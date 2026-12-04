import 'package:application/ports/access_token.dart';
import 'package:application/ports/i_token_store.dart';
import 'package:domain/shared/optional.dart';

/// A token store kept in memory, for tests.
final class FakeTokenStore implements ITokenStore {
  /// Creates a store where nobody signed in.
  FakeTokenStore() : _token = const Optional.none();

  /// Creates a store that starts with [token] kept.
  FakeTokenStore.keeping(AccessToken token) : _token = Optional.of(token);

  Optional<AccessToken> _token;

  /// The value of the token kept, or `none` when nobody signed in.
  Future<String> keptValue() async =>
      _token.fold(some: (token) => token.value, none: () => 'none');

  @override
  Future<Optional<AccessToken>> read() async => _token;

  @override
  Future<void> keep(AccessToken token) async => _token = Optional.of(token);

  @override
  Future<void> clear() async => _token = const Optional.none();

  @override
  Future<void> forgetIfKept(AccessToken token) async {
    _token = _token.fold(
      some: (kept) => kept == token ? const Optional.none() : _token,
      none: () => _token,
    );
  }
}
