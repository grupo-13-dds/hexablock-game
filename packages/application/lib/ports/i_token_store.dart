import 'access_token.dart';

/// Where the device keeps the token of the player who signed in, between
/// launches.
///
/// Port: the application layer declares it, and an adapter implements it
/// (a file in the app's private folder, or memory in tests), so no use case
/// knows where the token lives.
abstract interface class ITokenStore {
  /// The token kept; `AccessToken.none` when nobody signed in.
  Future<AccessToken> read();

  /// Keeps [token], replacing the one kept before.
  Future<void> keep(AccessToken token);

  /// Forgets the token kept, so [read] gives `AccessToken.none`.
  Future<void> clear();
}
