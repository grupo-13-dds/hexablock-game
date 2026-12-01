/// The proof that a player signed in, which the remote ports send with the
/// calls that need a player: the backend's access token and when it
/// expires.
///
/// Value Object: immutable. A device where nobody signed in has no token:
/// the token store answers an `Optional<AccessToken>`, so a token always
/// has a value.
final class AccessToken {
  /// Creates the token [value], valid until [expiresAt].
  ///
  /// Throws [ArgumentError] when [value] is empty or only spaces.
  AccessToken(this.value, this.expiresAt) {
    if (value.trim().isEmpty) {
      throw ArgumentError.value(value, 'value', 'must not be empty');
    }
  }

  /// The token as the backend issued it.
  final String value;

  /// When the backend stops accepting the token. The client does not check
  /// it yet: the backend answers an expired token with a 401, which the use
  /// cases treat like any other refused token.
  final DateTime expiresAt;

  @override
  bool operator ==(Object other) =>
      other is AccessToken &&
      other.value == value &&
      other.expiresAt == expiresAt;

  @override
  int get hashCode => Object.hash(value, expiresAt);

  // The value is a secret, so it never reaches a log.
  @override
  String toString() => 'AccessToken(hidden)';
}
