/// What it takes to sign in a registered player: their [email] and
/// [password].
///
/// Immutable. The password is never logged: the logging aspect logs only a
/// use case's name (AOP-01).
final class LoginRequest {
  /// Creates the request.
  const LoginRequest({required this.email, required this.password});

  /// The email the player registered with.
  final String email;

  /// The player's password.
  final String password;
}
