/// What it takes to register a new player: an [email], the [username] the
/// leaderboards show, and a [password].
///
/// Immutable. The backend checks each field (a valid email, a free
/// username, a strong enough password) and the use case passes its refusal
/// on; the client adds no rule of its own (AGENTS.md, rule 6).
final class RegisterPlayerRequest {
  /// Creates the request.
  const RegisterPlayerRequest({
    required this.email,
    required this.username,
    required this.password,
  });

  /// The player's email, used to sign in.
  final String email;

  /// The name the leaderboards show.
  final String username;

  /// The player's password.
  final String password;
}
