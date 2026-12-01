import 'access_token.dart';

/// A player who just registered or logged in: who they are on the backend
/// and the [token] that proves it.
///
/// Value Object: immutable. It names the player, not a match: it is not a
/// session of the engine.
final class SignedInPlayer {
  /// Creates the player [playerId], shown as [username], signed in with
  /// [token].
  const SignedInPlayer({
    required this.playerId,
    required this.username,
    required this.token,
  });

  /// The backend's id of the player.
  final String playerId;

  /// The name the leaderboards show.
  final String username;

  /// The token the calls that need a player send.
  final AccessToken token;

  @override
  String toString() => 'SignedInPlayer($playerId, $username)';
}
