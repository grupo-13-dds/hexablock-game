import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @redo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redo;

  /// No description provided for @reload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get reload;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @loadingApp.
  ///
  /// In en, this message translates to:
  /// **'Loading HexaBlock'**
  String get loadingApp;

  /// No description provided for @scoreLabel.
  ///
  /// In en, this message translates to:
  /// **'SCORE'**
  String get scoreLabel;

  /// No description provided for @bestLabel.
  ///
  /// In en, this message translates to:
  /// **'BEST'**
  String get bestLabel;

  /// No description provided for @timeLabel.
  ///
  /// In en, this message translates to:
  /// **'TIME'**
  String get timeLabel;

  /// No description provided for @movesLabel.
  ///
  /// In en, this message translates to:
  /// **'MOVES'**
  String get movesLabel;

  /// No description provided for @bestScore.
  ///
  /// In en, this message translates to:
  /// **'Best: {score}'**
  String bestScore(String score);

  /// No description provided for @timeOf.
  ///
  /// In en, this message translates to:
  /// **'Time: {time}'**
  String timeOf(String time);

  /// No description provided for @streak.
  ///
  /// In en, this message translates to:
  /// **'Streak {count}'**
  String streak(int count);

  /// No description provided for @comboNice.
  ///
  /// In en, this message translates to:
  /// **'Nice!'**
  String get comboNice;

  /// No description provided for @comboGreat.
  ///
  /// In en, this message translates to:
  /// **'Great!'**
  String get comboGreat;

  /// No description provided for @comboSuperb.
  ///
  /// In en, this message translates to:
  /// **'Superb!'**
  String get comboSuperb;

  /// No description provided for @newGame.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get newGame;

  /// No description provided for @keepPlaying.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get keepPlaying;

  /// No description provided for @youWin.
  ///
  /// In en, this message translates to:
  /// **'You win!'**
  String get youWin;

  /// No description provided for @levelComplete.
  ///
  /// In en, this message translates to:
  /// **'{level} complete!'**
  String levelComplete(String level);

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @noMovesLeft.
  ///
  /// In en, this message translates to:
  /// **'No moves left'**
  String get noMovesLeft;

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get playAgain;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @clockStops.
  ///
  /// In en, this message translates to:
  /// **'The clock stops while you are here.'**
  String get clockStops;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @backToMenu.
  ///
  /// In en, this message translates to:
  /// **'Back to menu'**
  String get backToMenu;

  /// No description provided for @pointsShortOfBest.
  ///
  /// In en, this message translates to:
  /// **' points short of your best'**
  String get pointsShortOfBest;

  /// No description provided for @yourBestScore.
  ///
  /// In en, this message translates to:
  /// **'This is your best score'**
  String get yourBestScore;

  /// No description provided for @starsOf.
  ///
  /// In en, this message translates to:
  /// **'{earned} of {total} stars'**
  String starsOf(int earned, int total);

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @games.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get games;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @leaderboard.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboard;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @signedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get signedIn;

  /// No description provided for @syncNote.
  ///
  /// In en, this message translates to:
  /// **'Your bests sync with your account after each save.'**
  String get syncNote;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @createYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get createYourAccount;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signInPitch.
  ///
  /// In en, this message translates to:
  /// **'Save your records and appear on the leaderboard.'**
  String get signInPitch;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get emailHint;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @usernameHint.
  ///
  /// In en, this message translates to:
  /// **'How others see you on the leaderboard'**
  String get usernameHint;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get passwordHint;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get haveAccount;

  /// No description provided for @createAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAnAccount;

  /// No description provided for @yourPlace.
  ///
  /// In en, this message translates to:
  /// **'Your place'**
  String get yourPlace;

  /// No description provided for @playerIsYou.
  ///
  /// In en, this message translates to:
  /// **'{username} (you)'**
  String playerIsYou(String username);

  /// No description provided for @chooseLevel.
  ///
  /// In en, this message translates to:
  /// **'Choose a level'**
  String get chooseLevel;

  /// No description provided for @levelsCompleted.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} completed'**
  String levelsCompleted(int completed, int total);

  /// No description provided for @levelGridHint.
  ///
  /// In en, this message translates to:
  /// **'Win a level to unlock the next. Speed and few moves earn stars.'**
  String get levelGridHint;

  /// No description provided for @levelLocked.
  ///
  /// In en, this message translates to:
  /// **'Level {number}, locked'**
  String levelLocked(int number);

  /// No description provided for @levelNext.
  ///
  /// In en, this message translates to:
  /// **'Level {number}, next'**
  String levelNext(int number);

  /// No description provided for @levelWithStars.
  ///
  /// In en, this message translates to:
  /// **'Level {number}, {stars, plural, =1{1 star} other{{stars} stars}}'**
  String levelWithStars(int number, num stars);

  /// No description provided for @nextLevel.
  ///
  /// In en, this message translates to:
  /// **'Next level'**
  String get nextLevel;

  /// No description provided for @levels.
  ///
  /// In en, this message translates to:
  /// **'Levels'**
  String get levels;

  /// No description provided for @previousLevels.
  ///
  /// In en, this message translates to:
  /// **'Previous levels'**
  String get previousLevels;

  /// No description provided for @nextLevels.
  ///
  /// In en, this message translates to:
  /// **'Next levels'**
  String get nextLevels;

  /// No description provided for @levelNumber.
  ///
  /// In en, this message translates to:
  /// **'Level {number}'**
  String levelNumber(int number);

  /// No description provided for @turnLeft.
  ///
  /// In en, this message translates to:
  /// **'Turn left'**
  String get turnLeft;

  /// No description provided for @turnRight.
  ///
  /// In en, this message translates to:
  /// **'Turn right'**
  String get turnRight;

  /// No description provided for @piecesPage.
  ///
  /// In en, this message translates to:
  /// **'Pieces, page {page} of {pages}'**
  String piecesPage(int page, int pages);

  /// No description provided for @tilesOnBoard.
  ///
  /// In en, this message translates to:
  /// **'Tiles: {tiles}'**
  String tilesOnBoard(String tiles);

  /// No description provided for @noSlideLeft.
  ///
  /// In en, this message translates to:
  /// **'No slide is left: this game is over'**
  String get noSlideLeft;

  /// No description provided for @failure.
  ///
  /// In en, this message translates to:
  /// **'{what}: {error}'**
  String failure(String what, String error);

  /// No description provided for @matchNotStarted.
  ///
  /// In en, this message translates to:
  /// **'The match could not start'**
  String get matchNotStarted;

  /// No description provided for @levelNotStarted.
  ///
  /// In en, this message translates to:
  /// **'The level could not start'**
  String get levelNotStarted;

  /// No description provided for @matchNotResumed.
  ///
  /// In en, this message translates to:
  /// **'The match could not resume'**
  String get matchNotResumed;

  /// No description provided for @levelNotResumed.
  ///
  /// In en, this message translates to:
  /// **'The level could not resume'**
  String get levelNotResumed;

  /// No description provided for @matchNotPaused.
  ///
  /// In en, this message translates to:
  /// **'The match could not pause'**
  String get matchNotPaused;

  /// No description provided for @levelNotPaused.
  ///
  /// In en, this message translates to:
  /// **'The level could not pause'**
  String get levelNotPaused;

  /// No description provided for @levelNotRestarted.
  ///
  /// In en, this message translates to:
  /// **'The level could not restart'**
  String get levelNotRestarted;

  /// No description provided for @newGameNotStarted.
  ///
  /// In en, this message translates to:
  /// **'A new game could not start'**
  String get newGameNotStarted;

  /// No description provided for @pieceNotPlaced.
  ///
  /// In en, this message translates to:
  /// **'The piece could not be placed'**
  String get pieceNotPlaced;

  /// No description provided for @pieceNotTakenBack.
  ///
  /// In en, this message translates to:
  /// **'The piece could not be taken back'**
  String get pieceNotTakenBack;

  /// No description provided for @pieceNotPlacedAgain.
  ///
  /// In en, this message translates to:
  /// **'The piece could not be placed again'**
  String get pieceNotPlacedAgain;

  /// No description provided for @slideNotPlayed.
  ///
  /// In en, this message translates to:
  /// **'The slide could not be played'**
  String get slideNotPlayed;

  /// No description provided for @slideNotTakenBack.
  ///
  /// In en, this message translates to:
  /// **'The slide could not be taken back'**
  String get slideNotTakenBack;

  /// No description provided for @slideNotPlayedAgain.
  ///
  /// In en, this message translates to:
  /// **'The slide could not be played again'**
  String get slideNotPlayedAgain;

  /// No description provided for @matchNotGoingOn.
  ///
  /// In en, this message translates to:
  /// **'The match could not go on'**
  String get matchNotGoingOn;

  /// No description provided for @music.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get music;

  /// No description provided for @soundEffects.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get soundEffects;

  /// No description provided for @visualEffects.
  ///
  /// In en, this message translates to:
  /// **'Visual effects'**
  String get visualEffects;

  /// No description provided for @visualEffectsDetail.
  ///
  /// In en, this message translates to:
  /// **'Glows and moving decorations'**
  String get visualEffectsDetail;

  /// No description provided for @gestureHelp.
  ///
  /// In en, this message translates to:
  /// **'Gesture help'**
  String get gestureHelp;

  /// No description provided for @gestureHelpDetail.
  ///
  /// In en, this message translates to:
  /// **'A hand shows how to play when you leave the screen untouched for a few seconds'**
  String get gestureHelpDetail;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @phoneLanguage.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneLanguage;

  /// No description provided for @credits.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get credits;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get licenses;

  /// No description provided for @creditLook.
  ///
  /// In en, this message translates to:
  /// **'Look: ours, inspired by Block Blast-style games.'**
  String get creditLook;

  /// No description provided for @creditSounds.
  ///
  /// In en, this message translates to:
  /// **'Sounds and music: composed and synthesized by the team with Claude (AI), no samples from elsewhere.'**
  String get creditSounds;

  /// No description provided for @creditFonts.
  ///
  /// In en, this message translates to:
  /// **'Fonts: Fredoka and Nunito (Open Font License).'**
  String get creditFonts;

  /// No description provided for @creditTranslation.
  ///
  /// In en, this message translates to:
  /// **'Spanish text: written by the team with Claude (AI).'**
  String get creditTranslation;

  /// No description provided for @creditLibraries.
  ///
  /// In en, this message translates to:
  /// **'Translations: Flutter\'s flutter_localizations and the intl package (BSD license).'**
  String get creditLibraries;

  /// No description provided for @dragPieceOntoBoard.
  ///
  /// In en, this message translates to:
  /// **'Drag a piece onto the board'**
  String get dragPieceOntoBoard;

  /// No description provided for @swipeSixDirections.
  ///
  /// In en, this message translates to:
  /// **'Swipe in any of the six directions'**
  String get swipeSixDirections;

  /// No description provided for @dragPieceIntoPlace.
  ///
  /// In en, this message translates to:
  /// **'Drag the piece into place'**
  String get dragPieceIntoPlace;

  /// No description provided for @accountSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in.'**
  String get accountSignedIn;

  /// No description provided for @accountSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Signed out.'**
  String get accountSignedOut;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get somethingWentWrong;

  /// No description provided for @serverUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check the connection and try again.'**
  String get serverUnreachable;

  /// No description provided for @wrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password.'**
  String get wrongCredentials;

  /// No description provided for @serverProblem.
  ///
  /// In en, this message translates to:
  /// **'The server had a problem. Try again later.'**
  String get serverProblem;

  /// No description provided for @detailsRefused.
  ///
  /// In en, this message translates to:
  /// **'The server refused these details. Check them and try again.'**
  String get detailsRefused;

  /// No description provided for @emailTaken.
  ///
  /// In en, this message translates to:
  /// **'That email is already registered.'**
  String get emailTaken;

  /// No description provided for @usernameTaken.
  ///
  /// In en, this message translates to:
  /// **'That username is already taken.'**
  String get usernameTaken;

  /// No description provided for @weakPassword.
  ///
  /// In en, this message translates to:
  /// **'The password is too short.'**
  String get weakPassword;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'That email is not valid.'**
  String get invalidEmail;

  /// No description provided for @invalidUsername.
  ///
  /// In en, this message translates to:
  /// **'That username is not valid: use 3 to 20 letters, digits or underscores.'**
  String get invalidUsername;

  /// No description provided for @noScoresYet.
  ///
  /// In en, this message translates to:
  /// **'No scores yet.'**
  String get noScoresYet;

  /// No description provided for @overall.
  ///
  /// In en, this message translates to:
  /// **'Overall'**
  String get overall;

  /// No description provided for @rankingUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The ranking could not be read. Try again later.'**
  String get rankingUnreadable;

  /// No description provided for @endless.
  ///
  /// In en, this message translates to:
  /// **'Endless'**
  String get endless;

  /// No description provided for @bestStat.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get bestStat;

  /// No description provided for @goalStat.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goalStat;

  /// No description provided for @everyLevelWon.
  ///
  /// In en, this message translates to:
  /// **'Every level won'**
  String get everyLevelWon;

  /// No description provided for @nextLevelStatus.
  ///
  /// In en, this message translates to:
  /// **'Next: level {number}'**
  String nextLevelStatus(int number);

  /// No description provided for @levelStat.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get levelStat;

  /// No description provided for @levelOf.
  ///
  /// In en, this message translates to:
  /// **'{reached} of {total}'**
  String levelOf(int reached, int total);

  /// No description provided for @starsStat.
  ///
  /// In en, this message translates to:
  /// **'Stars'**
  String get starsStat;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
