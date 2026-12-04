/// What it takes to sign in a registered player: their [email] and
/// [password].
///
/// Immutable. The password is never logged: the logging aspect never logs a
/// use case's input (AOP-01).
final class LogInRequest {
  /// Creates the request.
  const LogInRequest({required this.email, required this.password});

  /// The email the player registered with.
  final String email;

  /// The player's password.
  final String password;
}
