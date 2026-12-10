import 'package:adapters/presenters/account/i_account_texts.dart';
import 'package:adapters/presenters/home/i_featured_card_texts.dart';
import 'package:adapters/presenters/leaderboard/i_leaderboard_texts.dart';

/// The account's texts in English, as the app's English translation says
/// them, so a test reads the messages a player reads.
final class FakeAccountTexts implements IAccountTexts {
  const FakeAccountTexts();

  @override
  String get signIn => 'Sign in';

  @override
  String get signedIn => 'Signed in.';

  @override
  String get signedOut => 'Signed out.';

  @override
  String get unexpected => 'Something went wrong. Try again.';

  @override
  String get offline =>
      'Cannot reach the server. Check the connection and try again.';

  @override
  String get wrongCredentials => 'Wrong email or password.';

  @override
  String get serverProblem => 'The server had a problem. Try again later.';

  @override
  String get refused =>
      'The server refused these details. Check them and try again.';

  @override
  String get emailTaken => 'That email is already registered.';

  @override
  String get usernameTaken => 'That username is already taken.';

  @override
  String get weakPassword => 'The password is too short.';

  @override
  String get invalidEmail => 'That email is not valid.';

  @override
  String get invalidUsername =>
      'That username is not valid: use 3 to 20 letters, digits or '
      'underscores.';
}

/// The leaderboard's texts in English.
final class FakeLeaderboardTexts implements ILeaderboardTexts {
  const FakeLeaderboardTexts();

  @override
  String get noScores => 'No scores yet.';

  @override
  String get overall => 'Overall';

  @override
  String levelRanking(int number) => 'Level $number';

  @override
  String get unreadable => 'The ranking could not be read. Try again later.';

  @override
  String get offline =>
      'Cannot reach the server. Check the connection and try again.';
}

/// The featured cards' texts in English.
final class FakeFeaturedCardTexts implements IFeaturedCardTexts {
  const FakeFeaturedCardTexts();

  @override
  String get endless => 'Endless';

  @override
  String get best => 'Best';

  @override
  String get goal => 'Goal';

  @override
  String get everyLevelWon => 'Every level won';

  @override
  String nextLevel(int number) => 'Next: level $number';

  @override
  String get level => 'Level';

  @override
  String levelOf(int reached, int total) => '$reached of $total';

  @override
  String get stars => 'Stars';
}
