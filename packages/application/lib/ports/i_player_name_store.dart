import 'package:domain/shared/optional.dart';

/// Where the device keeps the username of the player who signed in, between
/// launches, so the menu can name them without asking the backend.
///
/// Port: the application layer declares it, and an adapter implements it
/// (a file in the app's private folder, or memory in tests). It sits beside
/// `ITokenStore`, which keeps the proof of the sign-in; the name alone
/// signs nobody in.
abstract interface class IPlayerNameStore {
  /// The username kept; empty when nobody signed in.
  Future<Optional<String>> read();

  /// Keeps [username], replacing the one kept before.
  Future<void> keep(String username);

  /// Forgets the username kept, so [read] gives an empty optional.
  Future<void> clear();
}
