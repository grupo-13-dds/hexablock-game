/// What the account screen and the menu's account button draw: whether a
/// player is signed in, the text that names them, whether a call is under
/// way, and the message of the last action (API-01).
///
/// Immutable data. The presenter writes every text, so a view draws it as
/// it comes and reads no failure.
final class AccountViewModel {
  /// Creates the view model.
  const AccountViewModel({
    required this.signedIn,
    required this.label,
    required this.busy,
    required this.message,
  });

  /// Whether a player is signed in on this device.
  final bool signedIn;

  /// The signed-in player's username, or "Sign in" when nobody is.
  final String label;

  /// Whether a sign-in, a registration or a sign-out is under way, so the
  /// view turns its buttons off.
  final bool busy;

  /// What the last action ended with, for example "Wrong email or
  /// password."; empty when there is nothing to tell.
  final String message;
}
