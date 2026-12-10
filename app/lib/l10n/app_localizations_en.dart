// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get back => 'Back';

  @override
  String get pause => 'Pause';

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String get reload => 'Reload';

  @override
  String get loading => 'Loading';

  @override
  String get loadingApp => 'Loading HexaBlock';

  @override
  String get scoreLabel => 'SCORE';

  @override
  String get bestLabel => 'BEST';

  @override
  String get timeLabel => 'TIME';

  @override
  String get movesLabel => 'MOVES';

  @override
  String bestScore(String score) {
    return 'Best: $score';
  }

  @override
  String timeOf(String time) {
    return 'Time: $time';
  }

  @override
  String streak(int count) {
    return 'Streak $count';
  }

  @override
  String get comboNice => 'Nice!';

  @override
  String get comboGreat => 'Great!';

  @override
  String get comboSuperb => 'Superb!';

  @override
  String get newGame => 'New game';

  @override
  String get keepPlaying => 'Keep playing';

  @override
  String get youWin => 'You win!';

  @override
  String levelComplete(String level) {
    return '$level complete!';
  }

  @override
  String get menu => 'Menu';

  @override
  String get noMovesLeft => 'No moves left';

  @override
  String get playAgain => 'Play again';

  @override
  String get paused => 'Paused';

  @override
  String get clockStops => 'The clock stops while you are here.';

  @override
  String get resume => 'Resume';

  @override
  String get restart => 'Restart';

  @override
  String get backToMenu => 'Back to menu';

  @override
  String get pointsShortOfBest => ' points short of your best';

  @override
  String get yourBestScore => 'This is your best score';

  @override
  String starsOf(int earned, int total) {
    return '$earned of $total stars';
  }

  @override
  String get play => 'Play';

  @override
  String get games => 'Games';

  @override
  String get settings => 'Settings';

  @override
  String get leaderboard => 'Leaderboard';

  @override
  String get account => 'Account';

  @override
  String get signedIn => 'Signed in';

  @override
  String get syncNote => 'Your bests sync with your account after each save.';

  @override
  String get signOut => 'Sign out';

  @override
  String get createYourAccount => 'Create your account';

  @override
  String get signIn => 'Sign in';

  @override
  String get signInPitch => 'Save your records and appear on the leaderboard.';

  @override
  String get email => 'Email';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get username => 'Username';

  @override
  String get usernameHint => 'How others see you on the leaderboard';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => 'Your password';

  @override
  String get createAccount => 'Create account';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get createAnAccount => 'Create an account';

  @override
  String get yourPlace => 'Your place';

  @override
  String playerIsYou(String username) {
    return '$username (you)';
  }

  @override
  String get chooseLevel => 'Choose a level';

  @override
  String levelsCompleted(int completed, int total) {
    return '$completed of $total completed';
  }

  @override
  String get levelGridHint =>
      'Win a level to unlock the next. Speed and few moves earn stars.';

  @override
  String levelLocked(int number) {
    return 'Level $number, locked';
  }

  @override
  String levelNext(int number) {
    return 'Level $number, next';
  }

  @override
  String levelWithStars(int number, num stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: '$stars stars',
      one: '1 star',
    );
    return 'Level $number, $_temp0';
  }

  @override
  String get nextLevel => 'Next level';

  @override
  String get levels => 'Levels';

  @override
  String get previousLevels => 'Previous levels';

  @override
  String get nextLevels => 'Next levels';

  @override
  String levelNumber(int number) {
    return 'Level $number';
  }

  @override
  String get turnLeft => 'Turn left';

  @override
  String get turnRight => 'Turn right';

  @override
  String piecesPage(int page, int pages) {
    return 'Pieces, page $page of $pages';
  }

  @override
  String tilesOnBoard(String tiles) {
    return 'Tiles: $tiles';
  }

  @override
  String get noSlideLeft => 'No slide is left: this game is over';

  @override
  String failure(String what, String error) {
    return '$what: $error';
  }

  @override
  String get matchNotStarted => 'The match could not start';

  @override
  String get levelNotStarted => 'The level could not start';

  @override
  String get matchNotResumed => 'The match could not resume';

  @override
  String get levelNotResumed => 'The level could not resume';

  @override
  String get matchNotPaused => 'The match could not pause';

  @override
  String get levelNotPaused => 'The level could not pause';

  @override
  String get levelNotRestarted => 'The level could not restart';

  @override
  String get newGameNotStarted => 'A new game could not start';

  @override
  String get pieceNotPlaced => 'The piece could not be placed';

  @override
  String get pieceNotTakenBack => 'The piece could not be taken back';

  @override
  String get pieceNotPlacedAgain => 'The piece could not be placed again';

  @override
  String get slideNotPlayed => 'The slide could not be played';

  @override
  String get slideNotTakenBack => 'The slide could not be taken back';

  @override
  String get slideNotPlayedAgain => 'The slide could not be played again';

  @override
  String get matchNotGoingOn => 'The match could not go on';

  @override
  String get music => 'Music';

  @override
  String get soundEffects => 'Sound effects';

  @override
  String get visualEffects => 'Visual effects';

  @override
  String get visualEffectsDetail => 'Glows and moving decorations';

  @override
  String get gestureHelp => 'Gesture help';

  @override
  String get gestureHelpDetail =>
      'A hand shows how to play when you leave the screen untouched for a few seconds';

  @override
  String get language => 'Language';

  @override
  String get phoneLanguage => 'Phone';

  @override
  String get credits => 'Credits';

  @override
  String get licenses => 'Licenses';

  @override
  String get creditLook => 'Look: ours, inspired by Block Blast-style games.';

  @override
  String get creditSounds =>
      'Sounds and music: composed and synthesized by the team with Claude (AI), no samples from elsewhere.';

  @override
  String get creditFonts => 'Fonts: Fredoka and Nunito (Open Font License).';

  @override
  String get creditTranslation =>
      'Spanish text: written by the team with Claude (AI).';

  @override
  String get creditLibraries =>
      'Translations: Flutter\'s flutter_localizations and the intl package (BSD license).';

  @override
  String get dragPieceOntoBoard => 'Drag a piece onto the board';

  @override
  String get swipeSixDirections => 'Swipe in any of the six directions';

  @override
  String get dragPieceIntoPlace => 'Drag the piece into place';

  @override
  String get accountSignedIn => 'Signed in.';

  @override
  String get accountSignedOut => 'Signed out.';

  @override
  String get somethingWentWrong => 'Something went wrong. Try again.';

  @override
  String get serverUnreachable =>
      'Cannot reach the server. Check the connection and try again.';

  @override
  String get wrongCredentials => 'Wrong email or password.';

  @override
  String get serverProblem => 'The server had a problem. Try again later.';

  @override
  String get detailsRefused =>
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
      'That username is not valid: use 3 to 20 letters, digits or underscores.';

  @override
  String get noScoresYet => 'No scores yet.';

  @override
  String get overall => 'Overall';

  @override
  String get rankingUnreadable =>
      'The ranking could not be read. Try again later.';

  @override
  String get endless => 'Endless';

  @override
  String get bestStat => 'Best';

  @override
  String get goalStat => 'Goal';

  @override
  String get everyLevelWon => 'Every level won';

  @override
  String nextLevelStatus(int number) {
    return 'Next: level $number';
  }

  @override
  String get levelStat => 'Level';

  @override
  String levelOf(int reached, int total) {
    return '$reached of $total';
  }

  @override
  String get starsStat => 'Stars';
}
