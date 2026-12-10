import 'package:adapters/presenters/account/i_account_texts.dart';
import 'package:adapters/presenters/home/i_featured_card_texts.dart';
import 'package:adapters/presenters/leaderboard/i_leaderboard_texts.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

/// The presenters' texts, from the app's translations in the language
/// shown (APP-11).
///
/// Adapter of the texts ports the presenters declare: they stay free of
/// Flutter, and each text is read in [_locale]'s language when it is shown.
final class LocalizedTexts
    implements IAccountTexts, ILeaderboardTexts, IFeaturedCardTexts {
  /// Creates the texts, in the language of [_locale].
  const LocalizedTexts(this._locale);

  final ValueListenable<Locale> _locale;

  AppLocalizations get _now => lookupAppLocalizations(_locale.value);

  @override
  String get signIn => _now.signIn;

  @override
  String get signedIn => _now.accountSignedIn;

  @override
  String get signedOut => _now.accountSignedOut;

  @override
  String get unexpected => _now.somethingWentWrong;

  @override
  String get offline => _now.serverUnreachable;

  @override
  String get wrongCredentials => _now.wrongCredentials;

  @override
  String get serverProblem => _now.serverProblem;

  @override
  String get refused => _now.detailsRefused;

  @override
  String get emailTaken => _now.emailTaken;

  @override
  String get usernameTaken => _now.usernameTaken;

  @override
  String get weakPassword => _now.weakPassword;

  @override
  String get invalidEmail => _now.invalidEmail;

  @override
  String get invalidUsername => _now.invalidUsername;

  @override
  String get noScores => _now.noScoresYet;

  @override
  String get overall => _now.overall;

  @override
  String levelRanking(int number) => _now.levelNumber(number);

  @override
  String get unreadable => _now.rankingUnreadable;

  @override
  String get endless => _now.endless;

  @override
  String get best => _now.bestStat;

  @override
  String get goal => _now.goalStat;

  @override
  String get everyLevelWon => _now.everyLevelWon;

  @override
  String nextLevel(int number) => _now.nextLevelStatus(number);

  @override
  String get level => _now.levelStat;

  @override
  String levelOf(int reached, int total) => _now.levelOf(reached, total);

  @override
  String get stars => _now.starsStat;
}
