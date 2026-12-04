import 'package:domain/shared/optional.dart';

import 'access_token.dart';

/// Where the device keeps the token of the player who signed in, between
/// launches.
///
/// Port: the application layer declares it, and an adapter implements it
/// (a file in the app's private folder, or memory in tests), so no use case
/// knows where the token lives.
abstract interface class ITokenStore {
  /// The token kept; nothing when nobody signed in.
  Future<Optional<AccessToken>> read();

  /// Keeps [token], replacing the one kept before.
  Future<void> keep(AccessToken token);

  /// Forgets the token kept, so [read] gives nothing.
  Future<void> clear();

  /// Forgets the token kept only when it is [token] (compared by value), as
  /// one step: a [keep] issued meanwhile cannot land between the comparison
  /// and the deletion, so a newer token is never forgotten. Nothing happens
  /// when another token, or none, is kept.
  Future<void> forgetIfKept(AccessToken token);
}
