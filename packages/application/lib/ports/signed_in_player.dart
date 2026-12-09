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

  /// A line for the log that names no one: the logging aspect prints each
  /// sign-in's result, and a device's log can be read by other apps and
  /// tools, so it never carries the player's id or username.
  @override
  String toString() => 'a signed-in player';
}
