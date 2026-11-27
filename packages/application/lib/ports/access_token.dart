/// The proof that a player signed in, which the remote ports send with the
/// calls that need a player: the backend's access token and when it
/// expires.
///
/// Value Object: immutable. Special Case: [none] is the token of a device
/// where nobody signed in, so the token store always answers a token and no
/// reader handles a missing one; [isPresent] tells the two apart.
final class AccessToken {
  /// Creates the token [value], valid until [expiresAt].
  ///
  /// Throws [ArgumentError] when [value] is empty or only spaces: only
  /// [none] has no value.
  AccessToken(this.value, this.expiresAt) {
    if (value.trim().isEmpty) {
      throw ArgumentError.value(
        value,
        'value',
        'must not be empty; use AccessToken.none',
      );
    }
  }

  AccessToken._none()
    : value = '',
      expiresAt = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

  /// The token of a device where nobody signed in.
  static final AccessToken none = AccessToken._none();

  /// The token as the backend issued it; empty only for [none].
  final String value;

  /// When the backend stops accepting the token. The client does not check
  /// it yet: the backend answers an expired token with a 401, which the use
  /// cases treat like any other refused token.
  final DateTime expiresAt;

  /// Whether a player signed in: false only for [none].
  bool get isPresent => value.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      other is AccessToken &&
      other.value == value &&
      other.expiresAt == expiresAt;

  @override
  int get hashCode => Object.hash(value, expiresAt);

  // The value is a secret, so it never reaches a log.
  @override
  String toString() => isPresent ? 'AccessToken(hidden)' : 'AccessToken.none';
}
