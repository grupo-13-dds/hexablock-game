/// The texts the account presenter shows, in the player's language
/// (APP-11).
///
/// An output port: the presenter picks which text to show and the app,
/// which holds the translations, gives it in the language chosen. Read
/// each time a text is shown, so a change of language counts from the next
/// one.
abstract interface class IAccountTexts {
  /// The account button's label while nobody is signed in.
  String get signIn;

  /// Said once a sign-in or a registration worked.
  String get signedIn;

  /// Said once the player signed out.
  String get signedOut;

  /// Said when something failed that the player cannot fix.
  String get unexpected;

  /// Said when the server cannot be reached.
  String get offline;

  /// Said when the email or the password is wrong.
  String get wrongCredentials;

  /// Said when the server failed.
  String get serverProblem;

  /// Said when the server refused the details for a reason not listed.
  String get refused;

  /// Said when the email is already registered.
  String get emailTaken;

  /// Said when the username is already taken.
  String get usernameTaken;

  /// Said when the password is too short.
  String get weakPassword;

  /// Said when the email is not valid.
  String get invalidEmail;

  /// Said when the username is not valid.
  String get invalidUsername;
}
